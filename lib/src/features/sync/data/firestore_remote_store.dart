import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:matumizi/src/features/sync/data/remote_store.dart';

/// Stores each user's data under `users/<uid>/<collection>/<id>`, readable
/// and writable by that user only (see firestore.rules).
///
/// Firestore keeps a local cache and queues writes while offline, then
/// sends them when the connection is back.
class FirestoreRemoteStore implements RemoteStore {
  FirestoreRemoteStore(this._db, this._uid);

  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Map<String, dynamic>> _collection(String name) =>
      _db.collection('users').doc(_uid).collection(name);

  @override
  Stream<RemoteSnapshot> watch(String collection) => _collection(collection)
      // Also emits when the cache is confirmed by the server, which is how
      // [RemoteSnapshot.fromServer] becomes true.
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => RemoteSnapshot([
          for (final doc in snapshot.docs)
            RemoteDoc(
              doc.id,
              doc.data()['deleted'] == true
                  ? null
                  : Map<String, Object?>.from(doc.data()['data'] as Map),
            ),
        ], fromServer: !snapshot.metadata.isFromCache),
      );

  /// Whether Firestore reaches its server: false while it only has its
  /// cache (offline). Watches the settings document, which the sync
  /// already listens to (no extra read).
  Stream<bool> reachable() => _collection('settings')
      .doc('profile')
      .snapshots(includeMetadataChanges: true)
      .map((snapshot) => !snapshot.metadata.isFromCache);

  @override
  Future<void> put(String collection, String id, Map<String, Object?> data) =>
      _collection(collection).doc(id).set({
        'data': data,
        'deleted': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> deleteAll(List<String> collections) async {
    // Read from the server first: offline this throws before anything is
    // deleted (the cache could also be incomplete).
    final refs = <DocumentReference<Map<String, dynamic>>>[];
    for (final name in collections) {
      final snapshot = await _collection(
        name,
      ).get(const GetOptions(source: Source.server));
      refs.addAll(snapshot.docs.map((doc) => doc.reference));
    }
    // A batch holds at most 500 writes.
    for (var i = 0; i < refs.length; i += 450) {
      final batch = _db.batch();
      for (final ref in refs.skip(i).take(450)) {
        batch.delete(ref);
      }
      await batch.commit();
    }
  }

  @override
  Future<void> remove(String collection, String id) => _collection(
    collection,
  ).doc(id).set({'deleted': true, 'updatedAt': FieldValue.serverTimestamp()});
}
