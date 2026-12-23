import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/sync/application/attachment_sync.dart';
import 'package:matumizi/src/features/transaction/data/attachment_remote_repository.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:path/path.dart' as p;

import 'helpers/fake_attachment_remote.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: r'$');

Transaction expense(String id, {List<String> images = const []}) => Transaction(
  id: id,
  categoryId: 'food',
  type: TransactionType.expense,
  date: DateTime(2026, 12, 20),
  accountId: 'main',
  accountCurrency: usd,
  amountInAccountCurr: 10,
  images: images,
);

/// Waits, in real time, until [done] (the sync writes files and boxes).
Future<void> eventually(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late Directory dir;
  late HiveDataStore store;
  late AttachmentRepository files;
  late FakeAttachmentRemote remote;
  late AttachmentSync sync;

  Box<Transaction> transactions() =>
      store.box<Transaction>(HiveDataStore.transactionBoxName);
  Box<String> queue() => store.box<String>(HiveDataStore.attachmentSyncBoxName);

  /// A photo taken on this phone, as the form saves it.
  String photo(String name, [String content = 'receipt']) {
    final path = AttachmentRepository.pathOf(name);
    File(files.resolve(path))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
    return path;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('attachment_sync_test');
    store = HiveDataStore();
    await store.init(path: p.join(dir.path, 'hive'));
    await store.openSession('alice');
    files = AttachmentRepository(Directory(p.join(dir.path, 'docs')));
    remote = FakeAttachmentRemote();
    sync = AttachmentSync(
      remote: remote,
      files: files,
      dataStore: store,
      retryDelay: const Duration(milliseconds: 50),
    );
  });

  tearDown(() async {
    await sync.stop();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('a photo added on this phone is sent to the cloud', () async {
    await sync.start('alice');
    await transactions().add(expense('t1', images: [photo('a.jpg')]));
    await eventually(() => remote.files.containsKey('alice/a.jpg'));

    expect(String.fromCharCodes(remote.files['alice/a.jpg']!), 'receipt');
    await eventually(() => queue().get('a.jpg') == 'done');
    expect(queue().get('a.jpg'), 'done');
  });

  test('offline, the photo waits and goes once back online', () async {
    remote.online = false;
    await sync.start('alice');
    await transactions().add(expense('t1', images: [photo('a.jpg')]));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(remote.files, isEmpty);
    expect(queue().get('a.jpg'), 'upload');

    remote.online = true;
    await eventually(() => remote.files.containsKey('alice/a.jpg'));
    expect(remote.uploads, ['a.jpg']);
  });

  test('what is still to send survives a restart of the app', () async {
    remote.online = false;
    await sync.start('alice');
    await transactions().add(expense('t1', images: [photo('a.jpg')]));
    await eventually(() => queue().get('a.jpg') == 'upload');
    await sync.stop();

    remote.online = true;
    await sync.start('alice');
    await eventually(() => remote.files.containsKey('alice/a.jpg'));
    expect(remote.uploads, ['a.jpg']);
  });

  test('removing a photo deletes it in the cloud and on the phone', () async {
    await sync.start('alice');
    final a = photo('a.jpg');
    final b = photo('b.jpg');
    final key = await transactions().add(expense('t1', images: [a, b]));
    await eventually(() => remote.files.length == 2);

    await transactions().put(key, expense('t1', images: [b]));
    await eventually(() => !remote.files.containsKey('alice/a.jpg'));

    expect(remote.files.keys, ['alice/b.jpg']);
    expect(files.exists(a), isFalse);
    expect(files.exists(b), isTrue);
  });

  test(
    'deleting a transaction (here or elsewhere) deletes its photos',
    () async {
      await sync.start('alice');
      final key = await transactions().add(
        expense('t1', images: [photo('a.jpg')]),
      );
      await eventually(() => remote.files.isNotEmpty);

      await transactions().delete(key);
      await eventually(() => remote.files.isEmpty);
      expect(remote.deletes, ['a.jpg']);
      await eventually(() => queue().isEmpty);
      expect(queue().isEmpty, isTrue);
    },
  );

  test('a photo from another phone is downloaded when shown, never sent '
      'back', () async {
    remote.files['alice/other.jpg'] = Uint8List.fromList('theirs'.codeUnits);
    await sync.start('alice');
    const path = 'attachments/other.jpg';
    await transactions().add(expense('t1', images: [path]));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(remote.uploads, isEmpty);

    expect(await sync.ensureLocal(path), isTrue);
    expect(File(files.resolve(path)).readAsStringSync(), 'theirs');

    // Next start: already in the cloud, not sent again.
    await sync.stop();
    await sync.start('alice');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(remote.uploads, isEmpty);
  });

  test('not in the cloud yet: unavailable now, downloaded next time', () async {
    await sync.start('alice');
    const path = 'attachments/late.jpg';
    expect(await sync.ensureLocal(path), isFalse);
    expect(files.exists(path), isFalse);

    remote.files['alice/late.jpg'] = Uint8List.fromList([1, 2, 3]);
    expect(await sync.ensureLocal(path), isTrue);
  });

  test('offline or signed out: unavailable, nothing breaks', () async {
    remote.files['alice/x.jpg'] = Uint8List.fromList([1]);
    expect(await sync.ensureLocal('attachments/x.jpg'), isFalse);

    await sync.start('alice');
    remote.online = false;
    expect(await sync.ensureLocal('attachments/x.jpg'), isFalse);
  });

  test('a crafted path from the cloud never reaches the disk', () async {
    await sync.start('alice');
    for (final path in [
      '../../hive/transaction_alice.hive',
      '/not/on/this/phone.jpg',
      'attachments/../x.jpg',
      'profile/me.jpg',
    ]) {
      expect(await sync.ensureLocal(path), isFalse, reason: path);
    }
    expect(remote.downloads, isEmpty);
    expect(() => files.write('../x.jpg', Uint8List(1)), throwsArgumentError);
  });

  test('photos from before this version are sent once', () async {
    await transactions().add(expense('t1', images: [photo('old.jpg')]));
    await sync.start('alice');
    await eventually(() => queue().get('old.jpg') == 'done');

    await sync.stop();
    await sync.start('alice');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(remote.uploads, ['old.jpg']);
  });

  test('absolute paths from older versions stay on the phone', () async {
    final legacy = p.join(dir.path, 'IMG_1.jpg');
    File(legacy).writeAsStringSync('old');
    await sync.start('alice');
    await transactions().add(expense('t1', images: [legacy]));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(remote.uploads, isEmpty);
    expect(queue().isEmpty, isTrue);
  });

  test('account deletion erases the photos in the cloud; if it fails, they '
      'are sent again', () async {
    await sync.start('alice');
    await transactions().add(expense('t1', images: [photo('a.jpg')]));
    await eventually(() => queue().get('a.jpg') == 'done');
    await sync.stop();

    remote.online = false;
    await expectLater(sync.deleteCloudFiles('alice'), throwsA(anything));
    expect(queue().get('a.jpg'), 'upload');

    remote.online = true;
    await sync.deleteCloudFiles('alice');
    expect(remote.files, isEmpty);
  });

  test('the Storage rules accept only images: the type goes with each '
      'file', () {
    expect(contentTypeOf('a.jpg'), 'image/jpeg');
    expect(contentTypeOf('a.JPEG'), 'image/jpeg');
    expect(contentTypeOf('a.png'), 'image/png');
    expect(contentTypeOf('a.heic'), 'image/heic');
  });
}
