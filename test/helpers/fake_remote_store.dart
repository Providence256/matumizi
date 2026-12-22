import 'dart:async';

import 'package:matumizi/src/features/sync/data/remote_store.dart';

/// The cloud, in memory: several [FakeDevice]s share one server.
class FakeServer {
  final _collections = <String, Map<String, Map<String, Object?>?>>{};
  final _devices = <FakeDevice>[];

  Map<String, Map<String, Object?>?> collection(String name) =>
      _collections.putIfAbsent(name, () => {});

  /// Live records (tombstones excluded).
  Map<String, Map<String, Object?>> live(String name) => {
    for (final e in collection(name).entries)
      if (e.value != null) e.key: e.value!,
  };

  void _write(String name, String id, Map<String, Object?>? data) {
    collection(name)[id] = data == null ? null : {...data};
    for (final device in _devices) {
      if (device.online) device._emit(name);
    }
  }
}

/// One device's connection to the [FakeServer]. Offline, writes are queued
/// (like Firestore) and sent on [goOnline].
class FakeDevice implements RemoteStore {
  FakeDevice(this.server) {
    server._devices.add(this);
  }

  final FakeServer server;
  bool online = true;
  final _queue = <(String, String, Map<String, Object?>?)>[];
  final _controllers = <String, List<StreamController<RemoteSnapshot>>>{};

  /// Every write this device sent, to check nothing is echoed back.
  final writes = <String>[];

  void goOffline() => online = false;

  void goOnline() {
    online = true;
    for (final (name, id, data) in _queue) {
      server._write(name, id, data);
    }
    _queue.clear();
    for (final name in _controllers.keys) {
      _emit(name);
    }
  }

  void _emit(String name) {
    final snapshot = RemoteSnapshot([
      for (final e in server.collection(name).entries)
        RemoteDoc(e.key, e.value == null ? null : {...e.value!}),
    ], fromServer: online);
    for (final controller in _controllers[name] ?? const []) {
      controller.add(snapshot);
    }
  }

  @override
  Stream<RemoteSnapshot> watch(String collection) {
    final controller = StreamController<RemoteSnapshot>();
    _controllers.putIfAbsent(collection, () => []).add(controller);
    // Like Firestore: the current state right away.
    scheduleMicrotask(() {
      if (online) {
        _emit(collection);
      } else {
        controller.add(const RemoteSnapshot([], fromServer: false));
      }
    });
    return controller.stream;
  }

  @override
  Future<void> put(String collection, String id, Map<String, Object?> data) =>
      _send(collection, id, data);

  @override
  Future<void> remove(String collection, String id) =>
      _send(collection, id, null);

  @override
  Future<void> deleteAll(List<String> collections) async {
    if (!online) throw StateError('offline');
    for (final name in collections) {
      server.collection(name).clear();
    }
  }

  Future<void> _send(String name, String id, Map<String, Object?>? data) async {
    writes.add('$name/$id');
    if (online) {
      server._write(name, id, data);
    } else {
      _queue.add((name, id, data));
    }
  }
}
