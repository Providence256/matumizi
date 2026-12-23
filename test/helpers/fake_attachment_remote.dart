import 'dart:io';
import 'dart:typed_data';

import 'package:matumizi/src/features/transaction/data/attachment_remote_repository.dart';

/// Firebase Storage, in memory. Offline, every call fails (Storage has no
/// queue of its own).
class FakeAttachmentRemote implements AttachmentRemoteRepository {
  /// `<uid>/<name>` -> content.
  final files = <String, Uint8List>{};
  bool online = true;

  /// Every call that reached the "server", to check what was (not) sent.
  final uploads = <String>[];
  final downloads = <String>[];
  final deletes = <String>[];

  void _check() {
    if (!online) throw const SocketException('offline');
  }

  @override
  Future<void> upload(String uid, String name, File file) async {
    _check();
    files['$uid/$name'] = await file.readAsBytes();
    uploads.add(name);
  }

  @override
  Future<Uint8List?> download(String uid, String name) async {
    _check();
    downloads.add(name);
    return files['$uid/$name'];
  }

  @override
  Future<void> delete(String uid, String name) async {
    _check();
    files.remove('$uid/$name');
    deletes.add(name);
  }

  @override
  Future<void> deleteAll(String uid) async {
    _check();
    files.removeWhere((key, _) => key.startsWith('$uid/'));
  }
}
