import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/utils/local_storage/hive_encryption.dart';

class MemoryStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

const secret = 'Boulangerie du coin';
const uid = 'u1';
final categoriesBox = HiveDataStore.userBoxName(
  HiveDataStore.categoryBoxName,
  uid,
);

Category category(String id, String title) => Category(
  id: id,
  title: title,
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_encryption');
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  /// Opens the app's storage as at a start of the app; [keys] null is a
  /// version without encryption.
  Future<HiveDataStore> start(SecureStore? keys) async {
    await Hive.close();
    final store = HiveDataStore(keys: keys);
    await store.init(path: dir.path);
    await store.openSession(uid);
    return store;
  }

  List<String> titles(HiveDataStore store) => store
      .box<Category>(HiveDataStore.categoryBoxName)
      .values
      .map((c) => c.title)
      .toList();

  /// What a thief reading the phone's files would see.
  bool fileShows(String box, String text) {
    final bytes = File(
      '${dir.path}/${box.toLowerCase()}.hive',
    ).readAsBytesSync();
    return latin1.decode(bytes).contains(text);
  }

  Future<void> writeSample(HiveDataStore store) async {
    final categories = store.box<Category>(HiveDataStore.categoryBoxName);
    await categories.add(category('b', secret));
    await categories.add(category('a', 'Loyer'));
  }

  test('a new install stores the data encrypted, and reads it back', () async {
    final keys = MemoryStore();
    await writeSample(await start(keys));
    expect(fileShows(categoriesBox, secret), isFalse);

    final store = await start(keys);
    expect(titles(store), [secret, 'Loyer']);
    expect(keys.values, contains(HiveEncryption.keyName));
  });

  test('plain data of an older version is encrypted, nothing lost', () async {
    await writeSample(await start(null));
    expect(fileShows(categoriesBox, secret), isTrue);

    final keys = MemoryStore();
    var store = await start(keys);
    // Same order, and new entries go after (auto keys continue).
    expect(titles(store), [secret, 'Loyer']);
    await store
        .box<Category>(HiveDataStore.categoryBoxName)
        .add(category('c', 'Cinéma'));
    expect(fileShows(categoriesBox, secret), isFalse);
    expect(
      dir.listSync().where((f) => f.path.contains('_encrypting')),
      isEmpty,
    );

    store = await start(keys);
    expect(titles(store), [secret, 'Loyer', 'Cinéma']);
  });

  test(
    'an encryption stopped after the copy is finished on next start',
    () async {
      await writeSample(await start(null));
      await Hive.close();

      // State left by a run stopped right after copying: an encrypted copy,
      // the plain box still there.
      final key = Hive.generateSecureKey();
      final keys = MemoryStore()
        ..values[HiveEncryption.keyName] = base64Encode(key);
      Hive.init(dir.path);
      final plain = await Hive.openBox<Category>(categoriesBox);
      final copy = await Hive.openBox<Category>(
        '${categoriesBox}_encrypting',
        encryptionCipher: HiveAesCipher(key),
      );
      await copy.putAll(plain.toMap());
      final preferences = await Hive.openBox<String>(
        HiveDataStore.preferencesBoxName,
      );
      await preferences.put(
        'encrypted:${categoriesBox.toLowerCase()}',
        'copied',
      );

      final store = await start(keys);
      expect(titles(store), [secret, 'Loyer']);
      expect(fileShows(categoriesBox, secret), isFalse);
    },
  );

  test('a half-made copy is thrown away and made again', () async {
    await writeSample(await start(null));
    await Hive.close();

    final key = Hive.generateSecureKey();
    final keys = MemoryStore()
      ..values[HiveEncryption.keyName] = base64Encode(key);
    Hive.init(dir.path);
    final copy = await Hive.openBox<Category>(
      '${categoriesBox}_encrypting',
      encryptionCipher: HiveAesCipher(key),
    );
    await copy.put(0, category('b', secret)); // Only the first one.

    final store = await start(keys);
    expect(titles(store), [secret, 'Loyer']);
  });

  test('without its key (backup restored on a new phone), the unreadable '
      'data is reset instead of blocking the app', () async {
    await writeSample(await start(MemoryStore()));

    final newPhone = MemoryStore();
    var store = await start(newPhone);
    // Empty: the sync downloads it again from the cloud.
    expect(titles(store), isEmpty);

    await writeSample(store);
    store = await start(newPhone);
    expect(titles(store), [secret, 'Loyer']);
  });

  test('an unreadable box is made again, empty, instead of a crash', () async {
    await start(null);
    await Hive.close();
    File(
      '${dir.path}/${HiveDataStore.preferencesBoxName.toLowerCase()}.hive',
    ).writeAsBytesSync(List.generate(64, (i) => 255 - i));

    final store = await start(MemoryStore());
    expect(titles(store), isEmpty);
  });

  test('deleting the account forgets its boxes', () async {
    final keys = MemoryStore();
    final store = await start(keys);
    await writeSample(store);
    await store.deleteUserData(uid);
    expect(
      store.preferences.keys.where((k) => '$k'.startsWith('encrypted:')),
      isEmpty,
    );
  });
}
