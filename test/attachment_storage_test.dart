import 'dart:io';

import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory picker;
  late AttachmentRepository storage;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('documents');
    picker = await Directory.systemTemp.createTemp('picker_cache');
    storage = AttachmentRepository(root);
  });

  tearDown(() async {
    await root.delete(recursive: true);
    if (await picker.exists()) await picker.delete(recursive: true);
  });

  test('copies the picked file and stores a relative path', () async {
    final picked = File(p.join(picker.path, 'IMG_001.jpg'))
      ..writeAsStringSync('receipt');

    final stored = await storage.import(picked.path);

    expect(p.isRelative(stored), isTrue);
    expect(stored, startsWith('attachments'));
    expect(p.extension(stored), '.jpg');

    // Survives the OS clearing the picker's temporary folder.
    await picker.delete(recursive: true);
    expect(File(storage.resolve(stored)).readAsStringSync(), 'receipt');
  });

  test('delete removes our copy but never touches outside files', () async {
    final picked = File(p.join(picker.path, 'a.png'))..writeAsStringSync('x');
    final stored = await storage.import(picked.path);

    await storage.delete(stored);
    expect(File(storage.resolve(stored)).existsSync(), isFalse);

    // Old absolute paths (from earlier app versions) are left alone.
    await storage.delete(picked.path);
    expect(picked.existsSync(), isTrue);
    expect(storage.resolve(picked.path), picked.path);
  });
}
