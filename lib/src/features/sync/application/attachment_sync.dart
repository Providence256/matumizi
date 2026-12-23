import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/sync/application/sync_failures.dart';
import 'package:matumizi/src/features/transaction/data/attachment_remote_repository.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// Keeps receipt photos in step with the cloud, while a user's session is
/// open ([start] / [stop], driven by UserSync).
///
/// Transactions carry their photos' paths (synced with them, through
/// Firestore); the files go through [remote] (Firebase Storage):
/// - a photo added on this phone is uploaded;
/// - a photo removed (or its transaction deleted), here or on another
///   phone, is deleted in the cloud and on this phone;
/// - a photo from another phone is downloaded when first shown
///   ([ensureLocal]).
///
/// Storage has no offline queue like Firestore: what is still to do is
/// kept in a box (file name -> [_upload] or [_delete]; [_done] once in the
/// cloud), so it survives a restart, and retried after [retryDelay].
class AttachmentSync {
  AttachmentSync({
    required this.remote,
    required this.files,
    required this.dataStore,
    SyncFailures? failures,
    this.retryDelay = const Duration(minutes: 1),
  }) : failures = failures ?? SyncFailures();

  final AttachmentRemoteRepository remote;
  final AttachmentRepository files;
  final HiveDataStore dataStore;
  final Duration retryDelay;
  final SyncFailures failures;

  static const _upload = 'upload';
  static const _delete = 'delete';
  static const _done = 'done';

  String? _uid;
  Box<String>? _state;
  StreamSubscription<BoxEvent>? _events;
  Timer? _retry;

  /// Each transaction's photos (by Hive key), to see which ones an edit or
  /// a deletion removed.
  final _photos = <dynamic, List<String>>{};

  bool _sending = false;
  bool _sendAgain = false;
  final _downloads = <String, Future<bool>>{};

  /// With [uid]'s boxes open (the session is open).
  Future<void> start(String uid) async {
    await stop();
    final state = dataStore.box<String>(HiveDataStore.attachmentSyncBoxName);
    final transactions = dataStore.box<Transaction>(
      HiveDataStore.transactionBoxName,
    );
    _uid = uid;
    _state = state;

    for (final key in transactions.keys) {
      final photos = transactions.get(key)!.images;
      _photos[key] = photos;
      // Taken before this version, or while the queue was lost: sent once.
      for (final path in photos) {
        final name = _syncableName(path);
        if (name != null && state.get(name) == null && files.exists(path)) {
          await state.put(name, _upload);
        }
      }
    }
    _events = transactions.watch().listen(_onTransaction);
    _send();
  }

  Future<void> stop() async {
    _uid = null;
    _state = null;
    _retry?.cancel();
    _retry = null;
    _photos.clear();
    _downloads.clear();
    await _events?.cancel();
    _events = null;
  }

  /// True once [path] (as stored in the transaction) is on this phone,
  /// downloading it if needed; false when it can't be had now (offline,
  /// not sent yet by the phone that took it, deleted).
  Future<bool> ensureLocal(String path) {
    if (files.exists(path)) return Future.value(true);
    final uid = _uid;
    final name = _syncableName(path);
    if (uid == null || name == null) return Future.value(false);
    return _downloads[path] ??= _download(uid, name, path).whenComplete(() {
      // A block, not `=>`: remove() returns this very future, which
      // whenComplete would then wait for, forever.
      _downloads.remove(path);
    });
  }

  /// Erases [uid]'s photos in the cloud (account deletion; the sync is
  /// stopped). If it fails, the deletion is cancelled and the sync
  /// restarts: the photos are then sent again.
  Future<void> deleteCloudFiles(String uid) async {
    if (dataStore.uid == uid) {
      final state = dataStore.box<String>(HiveDataStore.attachmentSyncBoxName);
      for (final name in state.keys.toList()) {
        if (state.get(name) == _done) await state.put(name, _upload);
      }
    }
    await remote.deleteAll(uid);
  }

  void _onTransaction(BoxEvent event) {
    final state = _state;
    if (state == null) return;
    final before = _photos.remove(event.key) ?? const <String>[];
    final after = event.deleted
        ? const <String>[]
        : (event.value as Transaction).images;
    if (!event.deleted) _photos[event.key] = after;

    for (final path in before) {
      final name = _syncableName(path);
      if (name == null || after.contains(path)) continue;
      // Removed here or on another phone: gone everywhere.
      unawaited(state.put(name, _delete));
      unawaited(files.delete(path));
    }
    for (final path in after) {
      final name = _syncableName(path);
      if (name == null || before.contains(path)) continue;
      // Only this phone's own new photos; one from another phone isn't
      // here yet (and is already in the cloud).
      if (state.get(name) != _done && files.exists(path)) {
        unawaited(state.put(name, _upload));
      }
    }
    _send();
  }

  /// One pass at a time; a change during a pass asks for another.
  void _send() {
    if (_sending) {
      _sendAgain = true;
      return;
    }
    _sending = true;
    unawaited(_sendLoop());
  }

  Future<void> _sendLoop() async {
    try {
      do {
        _sendAgain = false;
        await _sendPending();
      } while (_sendAgain && _uid != null);
    } finally {
      _sending = false;
    }
  }

  Future<void> _sendPending() async {
    final uid = _uid;
    final state = _state;
    if (uid == null || state == null) return;

    for (final name in state.keys.cast<String>().toList()) {
      if (_uid != uid) return;
      final job = state.get(name);
      final path = AttachmentRepository.pathOf(name);
      try {
        if (job == _upload) {
          if (!files.exists(path)) {
            // Deleted before it could be sent: nothing to send.
            await state.delete(name);
            continue;
          }
          await remote.upload(uid, name, File(files.resolve(path)));
          // Unless removed while it was being sent.
          if (_uid == uid && state.get(name) == _upload) {
            await state.put(name, _done);
          }
        } else if (job == _delete) {
          await remote.delete(uid, name);
          if (_uid == uid && state.get(name) == _delete) {
            await state.delete(name);
          }
        }
      } catch (e, st) {
        // Offline most of the time: tried again later, nothing is lost.
        failures.report(e, st, where: 'Receipt photo sync');
        _retry?.cancel();
        _retry = Timer(retryDelay, () {
          if (_uid == uid) _send();
        });
        return;
      }
    }
  }

  Future<bool> _download(String uid, String name, String path) async {
    try {
      final bytes = await remote.download(uid, name);
      if (bytes == null || _uid != uid) return false;
      await files.write(path, bytes);
      // Already in the cloud: never sent back from here.
      final state = _state;
      if (state != null && state.get(name) == null) {
        await state.put(name, _done);
      }
      return true;
    } catch (e, st) {
      failures.report(e, st, where: 'Receipt photo download');
      return false;
    }
  }

  static String? _syncableName(String path) =>
      AttachmentRepository.isSyncable(path)
      ? AttachmentRepository.nameOf(path)
      : null;
}

/// The running photo sync; null without cloud sync (tests, demo mode).
final attachmentSyncProvider = Provider<AttachmentSync?>((ref) => null);

/// Whether a receipt photo can be shown, downloading it if it was taken on
/// another phone. Not kept: asked again next time if it failed.
final attachmentAvailableProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, path) async {
      if (ref.watch(attachmentRepositoryProvider).exists(path)) return true;
      return await ref.watch(attachmentSyncProvider)?.ensureLocal(path) ??
          false;
    });
