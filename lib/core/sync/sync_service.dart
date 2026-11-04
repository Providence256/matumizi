import 'dart:async';

import 'package:expense_tracker/core/sync/remote_store.dart';
import 'package:expense_tracker/core/sync/sync_codecs.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

/// A local box kept in sync with a cloud collection.
class SyncCollection<T> {
  const SyncCollection(this.name, this.box, this.codec);

  final String name;
  final Box<T> box;
  final SyncCodec<T> codec;

  /// Created here, where [T] is the real type: from a
  /// `List<SyncCollection<dynamic>>` it would be lost, and calling the
  /// codec's functions would fail at runtime.
  _CollectionSync<T> _sync(RemoteStore remote) =>
      _CollectionSync<T>(this, remote);
}

/// Two-way sync between the user's Hive boxes and the cloud.
///
/// Hive stays the source the app reads (it works offline and synchronously);
/// this service mirrors every local change to the cloud and applies the
/// cloud's changes (made on another device) locally. Conflicts: the last
/// write that reaches the server wins, record by record.
class SyncService {
  SyncService({
    required RemoteStore remote,
    required List<SyncCollection<dynamic>> collections,
    SettingsSync? settings,
    this.onRemoteChanges,
  }) : _syncs = [
         for (final collection in collections) collection._sync(remote),
         ?settings,
       ];

  /// Called (debounced) with the names of the collections that received
  /// changes from the cloud, e.g. to rebuild balances.
  final void Function(Set<String> collections)? onRemoteChanges;

  final List<_SyncPart> _syncs;
  final _changed = <String>{};
  Timer? _notifyTimer;

  /// Completes once every collection has heard from the server, i.e. the
  /// data from other devices is on this one.
  Future<void> get initialSync => Future.wait([
    for (final sync in _syncs) sync.serverSeen.future,
    // A real Future<void>: Future.wait's is a Future<List<void>>, whose
    // timeout(onTimeout:) would reject a void callback at runtime.
  ]).then((_) {});

  void start() {
    for (final sync in _syncs) {
      sync.start(onChanged: _collectionChanged);
    }
  }

  void _collectionChanged(String name) {
    _changed.add(name);
    _notifyTimer?.cancel();
    _notifyTimer = Timer(const Duration(milliseconds: 300), () {
      final changed = {..._changed};
      _changed.clear();
      onRemoteChanges?.call(changed);
    });
  }

  Future<void> dispose() async {
    _notifyTimer?.cancel();
    for (final sync in _syncs) {
      await sync.dispose();
    }
  }
}

const _deleted = '<deleted>';

abstract class _SyncPart {
  Completer<void> get serverSeen;
  void start({required void Function(String name) onChanged});
  Future<void> dispose();
}

class _CollectionSync<T> implements _SyncPart {
  _CollectionSync(this.collection, this.remote);

  final SyncCollection<T> collection;
  final RemoteStore remote;

  @override
  final serverSeen = Completer<void>();

  /// Hive key <-> record id, to know which record a deletion was about.
  final _keyToId = <dynamic, String>{};
  final _idToKey = <String, dynamic>{};

  /// Last content known to be both here and in the cloud, by id. A local
  /// event matching it is the echo of a remote change: nothing to upload.
  final _synced = <String, String>{};

  StreamSubscription<BoxEvent>? _local;
  StreamSubscription<RemoteSnapshot>? _remote;

  /// Remote snapshots are applied one at a time, in order.
  Future<void> _queue = Future.value();

  Box<T> get box => collection.box;
  SyncCodec<T> get codec => collection.codec;
  String get name => collection.name;

  @override
  void start({required void Function(String name) onChanged}) {
    for (final key in box.keys) {
      _remember(key, codec.idOf(box.get(key) as T));
    }
    _local = box.watch().listen(_onLocal);
    _remote = remote
        .watch(name)
        .listen(
          (snapshot) =>
              _queue = _queue.then((_) => _onRemote(snapshot, onChanged)),
          onError: (Object e) => debugPrint('Sync $name: $e'),
        );
  }

  void _remember(dynamic key, String id) {
    _keyToId[key] = id;
    _idToKey[id] = key;
  }

  void _onLocal(BoxEvent event) {
    if (event.deleted) {
      final id = _keyToId.remove(event.key);
      if (id == null) return;
      _idToKey.remove(id);
      if (_synced[id] == _deleted) return;
      _synced[id] = _deleted;
      _send(remote.remove(name, id));
      return;
    }

    final value = event.value as T;
    final id = codec.idOf(value);
    _remember(event.key, id);
    _upload(id, value);
  }

  void _upload(String id, T value) {
    final data = codec.encode(value);
    final json = canonicalJson(data);
    if (_synced[id] == json) return;
    _synced[id] = json;
    _send(remote.put(name, id, data));
  }

  /// Writes complete only once the server has them (never, offline): they
  /// are fired and forgotten, Firestore retries them.
  void _send(Future<void> write) =>
      unawaited(write.catchError((Object e) => debugPrint('Sync $name: $e')));

  Future<void> _onRemote(
    RemoteSnapshot snapshot,
    void Function(String name) onChanged,
  ) async {
    var changed = false;

    for (final doc in snapshot.docs) {
      final key = _idToKey[doc.id];

      if (doc.isDeleted) {
        if (_synced[doc.id] == _deleted) continue;
        _synced[doc.id] = _deleted;
        if (key != null) {
          await box.delete(key);
          changed = true;
        }
        continue;
      }

      final json = canonicalJson(doc.data);
      if (_synced[doc.id] == json) continue;
      _synced[doc.id] = json;

      final local = key == null ? null : box.get(key);
      if (local != null && canonicalJson(codec.encode(local)) == json) {
        continue;
      }

      var value = codec.decode(doc.data!);
      if (local != null) value = codec.keepLocal(value, local);
      if (key != null) {
        await box.put(key, value);
      } else {
        _remember(await box.add(value), doc.id);
      }
      changed = true;
    }

    if (snapshot.fromServer && !serverSeen.isCompleted) {
      // First word from the server: upload what only this device has (data
      // from before sync, or recorded offline).
      final remoteIds = {for (final doc in snapshot.docs) doc.id};
      for (final key in box.keys.toList()) {
        final value = box.get(key) as T;
        final id = codec.idOf(value);
        if (!remoteIds.contains(id)) _upload(id, value);
      }
      serverSeen.complete();
    }

    if (changed) onChanged(name);
  }

  @override
  Future<void> dispose() async {
    await _local?.cancel();
    await _remote?.cancel();
    if (!serverSeen.isCompleted) serverSeen.complete();
  }
}

/// The user's settings that must follow them to another device: the
/// default currency, and whether they already set up their first account
/// (otherwise a new phone would send them through the setup again).
class SettingsSync implements _SyncPart {
  SettingsSync({
    required this.remote,
    required this.currencyBox,
    required this.flags,
    required this.currencyKey,
    required this.didAddFirstAccountKey,
  });

  static const collection = 'settings';
  static const docId = 'profile';

  final RemoteStore remote;
  final Box<dynamic> currencyBox;
  final Box<bool> flags;
  final String currencyKey;
  final String didAddFirstAccountKey;

  @override
  final serverSeen = Completer<void>();

  final _subscriptions = <StreamSubscription<dynamic>>[];
  String? _synced;

  Json get _local {
    final currency = currencyBox.get(currencyKey);
    return {
      'defaultCurrency': currency == null ? null : encodeCurrency(currency),
      'didAddFirstAccount': flags.get(didAddFirstAccountKey) ?? false,
    };
  }

  /// Defaults (not set up, no currency) say nothing: uploading them could
  /// overwrite the real settings another phone just sent.
  bool get _hasSettings =>
      currencyBox.get(currencyKey) != null ||
      (flags.get(didAddFirstAccountKey) ?? false);

  void _upload() {
    if (!_hasSettings) return;
    final data = _local;
    final json = canonicalJson(data);
    if (_synced == json) return;
    _synced = json;
    unawaited(
      remote
          .put(collection, docId, data)
          .catchError((Object e) => debugPrint('Sync settings: $e')),
    );
  }

  @override
  void start({required void Function(String name) onChanged}) {
    _subscriptions
      ..add(currencyBox.watch(key: currencyKey).listen((_) => _upload()))
      ..add(flags.watch(key: didAddFirstAccountKey).listen((_) => _upload()))
      ..add(
        remote
            .watch(collection)
            .listen(
              _onRemote,
              onError: (Object e) => debugPrint('Sync settings: $e'),
            ),
      );
  }

  Future<void> _onRemote(RemoteSnapshot snapshot) async {
    final doc = snapshot.docs.where((d) => d.id == docId).firstOrNull;
    final data = doc?.data;

    if (data != null) {
      _synced = canonicalJson(data);
      final currency = data['defaultCurrency'];
      if (currency != null &&
          canonicalJson(currency) != canonicalJson(_local['defaultCurrency'])) {
        await currencyBox.put(currencyKey, decodeCurrency(currency));
      }
      // Once set up, an account stays set up.
      if (data['didAddFirstAccount'] == true &&
          flags.get(didAddFirstAccountKey) != true) {
        await flags.put(didAddFirstAccountKey, true);
      }
      // The cloud knows less than this phone (e.g. another one uploaded
      // before this one): send what is known here.
      final remoteLacks =
          (currency == null && currencyBox.get(currencyKey) != null) ||
          (data['didAddFirstAccount'] != true &&
              (flags.get(didAddFirstAccountKey) ?? false));
      if (remoteLacks) {
        _synced = null;
        _upload();
      }
    }

    if (snapshot.fromServer && !serverSeen.isCompleted) {
      if (data == null) _upload();
      serverSeen.complete();
    }
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    if (!serverSeen.isCompleted) serverSeen.complete();
  }
}
