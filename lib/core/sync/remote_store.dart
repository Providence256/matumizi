/// A record as stored in the cloud. [data] is null for a deleted record
/// (a tombstone, kept so a device that was offline deletes it too instead
/// of uploading it again).
class RemoteDoc {
  const RemoteDoc(this.id, this.data);

  final String id;
  final Map<String, Object?>? data;

  bool get isDeleted => data == null;
}

/// All the records of a collection at one moment.
class RemoteSnapshot {
  const RemoteSnapshot(this.docs, {required this.fromServer});

  final List<RemoteDoc> docs;

  /// False when it only comes from the local cache (offline): absent
  /// records may then simply not be downloaded yet.
  final bool fromServer;
}

/// Where synced data lives: Firestore in the app, in memory in tests.
abstract class RemoteStore {
  /// Emits the whole collection every time it changes.
  Stream<RemoteSnapshot> watch(String collection);

  /// Writes are queued while offline: don't wait on them in the UI.
  Future<void> put(String collection, String id, Map<String, Object?> data);

  Future<void> remove(String collection, String id);

  /// Erases [collections] entirely, tombstones included (account deletion).
  /// Needs the network: fails, having erased nothing, when offline.
  Future<void> deleteAll(List<String> collections);
}
