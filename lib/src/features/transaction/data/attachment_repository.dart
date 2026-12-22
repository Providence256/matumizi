import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Keeps transaction attachments in the app's documents folder.
///
/// image_picker returns files in a temporary/cache folder that the OS may
/// clear at any time, so every picked image is copied here first. Stored
/// paths are relative (`attachments/<id>.jpg`) because on iOS the absolute
/// path of the app's folder changes with each app update.
class AttachmentRepository {
  AttachmentRepository(this._root);

  static const _folder = 'attachments';

  final Directory _root;

  static Future<AttachmentRepository> create() async =>
      AttachmentRepository(await getApplicationDocumentsDirectory());

  /// Copies [sourcePath] into [folder] and returns the relative path to
  /// store.
  Future<String> import(String sourcePath, {String folder = _folder}) async {
    final relative = p.join(
      folder,
      '${const Uuid().v4()}${p.extension(sourcePath)}',
    );
    final target = File(p.join(_root.path, relative));
    await target.parent.create(recursive: true);
    await File(sourcePath).copy(target.path);
    return relative;
  }

  /// Absolute path of a stored attachment. Absolute paths saved by older
  /// versions of the app are returned unchanged.
  String resolve(String storedPath) =>
      p.isAbsolute(storedPath) ? storedPath : p.join(_root.path, storedPath);

  Future<void> delete(String storedPath) async {
    // Only delete our own copies, never a file elsewhere on the device.
    if (p.isAbsolute(storedPath)) return;
    final file = File(resolve(storedPath));
    if (await file.exists()) await file.delete();
  }
}

/// Overridden in main() with an instance created by [AttachmentRepository.create].
final attachmentRepositoryProvider = Provider<AttachmentRepository>((ref) {
  throw UnimplementedError('attachmentRepositoryProvider must be overridden');
});
