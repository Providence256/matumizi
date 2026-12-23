import 'package:matumizi/src/features/sync/application/sync_failures.dart';
import 'dart:async';
import 'package:matumizi/src/features/sync/data/remote_store.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/sync/application/sync_service.dart';

const _deletedMarker = '<deleted>';

abstract class SyncPart {
  Completer<void> get serverSeen;
  void start({required void Function(String name) onChanged});
  Future<void> dispose();
}

class CollectionSync<T> implements SyncPart {
  CollectionSync(this.collection, this.remote, this._failures);

  final SyncCollection<T> collection;
  final RemoteStore remote;
  final SyncFailures _failures;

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
          onError: (Object e, StackTrace st) => _logFailure(e, st),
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
      if (_synced[id] == _deletedMarker) return;
      _synced[id] = _deletedMarker;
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
  void _send(Future<void> write) => unawaited(write.catchError(_logFailure));

  /// Offline: Firestore retries by itself. Refused by the server: it
  /// won't, and the user is told.
  void _logFailure(Object e, StackTrace st) =>
      _failures.report(e, st, where: 'Sync $name');

  Future<void> _onRemote(
    RemoteSnapshot snapshot,
    void Function(String name) onChanged,
  ) async {
    var changed = false;

    for (final doc in snapshot.docs) {
      final key = _idToKey[doc.id];

      if (doc.isDeleted) {
        if (_synced[doc.id] == _deletedMarker) continue;
        _synced[doc.id] = _deletedMarker;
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
