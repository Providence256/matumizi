import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

/// Receipt photos in the cloud, under `users/<uid>/attachments/<name>`.
/// [name] is the photo's file name on the phone (`<id>.jpg`).
abstract class AttachmentRemoteRepository {
  Future<void> upload(String uid, String name, File file);

  /// The photo, or null when the cloud doesn't have it (not sent yet by
  /// the phone that took it, or deleted).
  Future<Uint8List?> download(String uid, String name);

  /// Deleting a photo that isn't there is not an error.
  Future<void> delete(String uid, String name);

  /// Every photo of [uid] (account deletion). Needs the network.
  Future<void> deleteAll(String uid);
}

class FirebaseStorageAttachmentRepository
    implements AttachmentRemoteRepository {
  FirebaseStorageAttachmentRepository(this._storage);

  final FirebaseStorage _storage;

  /// Above the largest photo the app sends (1600 px, JPEG 80: well under
  /// 1 MB), below the 5 MB the Storage rules accept.
  static const maxSize = 5 * 1024 * 1024;

  Reference _folder(String uid) =>
      _storage.ref('users').child(uid).child('attachments');

  @override
  Future<void> upload(String uid, String name, File file) async {
    await _folder(uid)
        .child(name)
        .putFile(file, SettableMetadata(contentType: contentTypeOf(name)));
  }

  @override
  Future<Uint8List?> download(String uid, String name) async {
    try {
      return await _folder(uid).child(name).getData(maxSize);
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') return null;
      rethrow;
    }
  }

  @override
  Future<void> delete(String uid, String name) async {
    try {
      await _folder(uid).child(name).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }

  @override
  Future<void> deleteAll(String uid) async {
    final files = await _folder(uid).listAll();
    for (final file in files.items) {
      await file.delete();
    }
  }
}

/// The Storage rules only accept images.
String contentTypeOf(String name) => switch (p.extension(name).toLowerCase()) {
  '.png' => 'image/png',
  '.heic' => 'image/heic',
  '.heif' => 'image/heif',
  '.webp' => 'image/webp',
  '.gif' => 'image/gif',
  _ => 'image/jpeg',
};
