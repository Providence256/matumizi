import 'package:matumizi/src/features/sync/application/sync_failures.dart';
import 'dart:async';
import 'package:matumizi/src/features/sync/data/remote_store.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/sync/application/collection_sync.dart';
import 'package:matumizi/src/features/sync/application/settings_sync.dart';

/// A local box kept in sync with a cloud collection.
class SyncCollection<T> {
  const SyncCollection(this.name, this.box, this.codec);

  final String name;
  final Box<T> box;
  final SyncCodec<T> codec;

  /// Created here, where [T] is the real type: from a
  /// `List<SyncCollection<dynamic>>` it would be lost, and calling the
  /// codec's functions would fail at runtime.
  CollectionSync<T> _sync(RemoteStore remote, SyncFailures failures) =>
      CollectionSync<T>(this, remote, failures);

  /// Every record of [box] as JSON, as the cloud gets it (the full export).
  List<Json> encodeAll() => [
    for (final value in box.values) codec.encode(value),
  ];

  /// The records of [records] (JSON, from an export) whose id is not in
  /// [box] yet, each id once. Those that can't be read are left out and
  /// counted by [onUnreadable].
  List<T> missingFrom(List<Object?> records, {void Function()? onUnreadable}) {
    final known = {for (final value in box.values) codec.idOf(value)};
    final missing = <T>[];
    for (final record in records) {
      try {
        final value = codec.decode(Map<String, Object?>.from(record! as Map));
        if (known.add(codec.idOf(value))) missing.add(value);
      } catch (_) {
        onUnreadable?.call();
      }
    }
    return missing;
  }

  /// Adds [values] (from [missingFrom]) to [box]; the sync sends them to the
  /// cloud like any new record.
  Future<void> addAll(List<dynamic> values) async {
    for (final value in values) {
      await box.add(value as T);
    }
  }

  /// Replaces the records [change] gives a new JSON for (null: left as it
  /// is); the sync sends them to the cloud like any edit.
  Future<void> rewriteAll(Json? Function(Json json) change) async {
    for (final key in box.keys.toList()) {
      final value = box.get(key);
      if (value == null) continue;
      final json = change(codec.encode(value));
      if (json != null) await box.put(key, codec.decode(json));
    }
  }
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
    SyncFailures? failures,
  }) : _syncs = [
         for (final collection in collections)
           collection._sync(remote, failures ?? SyncFailures()),
         ?settings,
       ];

  /// Called (debounced) with the names of the collections that received
  /// changes from the cloud, e.g. to rebuild balances.
  final void Function(Set<String> collections)? onRemoteChanges;

  final List<SyncPart> _syncs;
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
