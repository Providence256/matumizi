import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/about/data/app_version.dart';
import 'package:matumizi/src/features/backup/application/backup_exporter.dart';
import 'package:matumizi/src/features/backup/domain/backup_format.dart';
import 'package:matumizi/src/features/backup/presentation/export_data_tile.dart';
import 'package:matumizi/src/features/demo/data/demo_seed.dart';
import 'package:matumizi/src/features/sync/application/user_collections.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:share_plus/share_plus.dart';
import 'package:toastification/toastification.dart';

void main() {
  late Directory dir;
  late HiveDataStore store;
  final now = DateTime.utc(2026, 12, 23, 9, 30);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('backup_export');
    store = HiveDataStore();
    await store.init(path: dir.path);
    await store.openSession('alice');
    await DemoSeed(store, lookupAppLocalizations(const Locale('fr'))).reset();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Map<String, dynamic> exportNow() {
    final exporter = BackupExporter(
      collections: () => userCollections(store),
      defaultCurrency: store.getDefaultCurrency,
      now: () => now,
    );
    return jsonDecode(exporter.export(appVersion: '1.0.0 (1)'))
        as Map<String, dynamic>;
  }

  test('says what it is: app, format, version, date', () {
    final backup = exportNow();
    expect(backup['app'], 'Matumizi');
    expect(backup['format'], BackupFormat.version);
    expect(backup['appVersion'], '1.0.0 (1)');
    expect(backup['exportedAt'], '2026-12-23T09:30:00.000Z');
    expect(
      (backup['settings'] as Map)['defaultCurrency'],
      currencyJson(store.getDefaultCurrency()),
    );
  });

  test('holds every kind of data the cloud has, record for record', () {
    final data = exportNow()['data'] as Map<String, dynamic>;
    final collections = userCollections(store);

    // Everything synced, except the settings document (above).
    expect(
      data.keys.toSet(),
      UserSync.allCollections.toSet()..remove('settings'),
    );
    for (final collection in collections) {
      expect(
        (data[collection.name] as List).length,
        collection.box.length,
        reason: collection.name,
      );
    }
    // The demo fills them all: nothing empty by mistake.
    expect(data.values.every((records) => (records as List).isNotEmpty), true);
  });

  test('reads back with the sync codecs (what a restore will do)', () {
    final data = exportNow()['data'] as Map<String, dynamic>;
    for (final collection in userCollections(store)) {
      for (final record in data[collection.name] as List) {
        final json = Map<String, Object?>.from(record as Map);
        final again = collection.codec.encode(collection.codec.decode(json));
        expect(canonicalJson(again), canonicalJson(json));
      }
    }
  });

  testWidgets('"Export my data" shares matumizi_<date>.json', (tester) async {
    final shared = <XFile>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
          backupFolderProvider.overrideWithValue(() async => dir),
          shareBackupFileProvider.overrideWithValue(
            (file, _) async => shared.add(file),
          ),
        ],
        child: ToastificationWrapper(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: ExportDataTile()),
          ),
        ),
      ),
    );

    await tester.runAsync(() async {
      await tester.tap(find.text('Exporter mes données'));
      for (var i = 0; i < 100 && shared.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });

    expect(shared, hasLength(1));
    expect(shared.single.mimeType, 'application/json');
    expect(
      shared.single.name,
      matches(RegExp(r'^matumizi_\d{4}-\d{2}-\d{2}\.json$')),
    );
    final text = await tester.runAsync(
      () => File(shared.single.path).readAsString(),
    );
    expect((jsonDecode(text!) as Map)['app'], 'Matumizi');
  });
}
