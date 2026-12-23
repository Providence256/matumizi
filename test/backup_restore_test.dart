import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/backup/application/backup_exporter.dart';
import 'package:matumizi/src/features/backup/application/backup_importer.dart';
import 'package:matumizi/src/features/backup/domain/backup_format.dart';
import 'package:matumizi/src/features/backup/presentation/restore_data_tile.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/demo/data/demo_seed.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/notifications/data/silent_notification_service.dart';
import 'package:matumizi/src/features/recurring/application/recurring_engine.dart';
import 'package:matumizi/src/features/sync/application/user_collections.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:toastification/toastification.dart';

void main() {
  late Directory dir;
  late HiveDataStore store;
  late String backup;

  /// The real importer, without notifications or recurring catch-up.
  final overrides = <Override>[];
  ProviderContainer container() {
    final c = ProviderContainer(overrides: overrides);
    addTearDown(c.dispose);
    return c;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('backup_restore');
    store = HiveDataStore();
    await store.init(path: dir.path);
    await store.openSession('alice');
    await DemoSeed(store, lookupAppLocalizations(const Locale('fr'))).reset();
    backup = BackupExporter(
      collections: () => userCollections(store),
      defaultCurrency: store.getDefaultCurrency,
    ).export(appVersion: '1.0.0 (1)');
    overrides
      ..clear()
      ..addAll([
        dataStoreProvider.overrideWithValue(store),
        notificationServiceProvider.overrideWithValue(
          SilentNotificationService(FlutterLocalNotificationsPlugin()),
        ),
        recurringEngineProvider.overrideWithValue(null),
      ]);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Map<String, int> counts() => {
    for (final c in userCollections(store)) c.name: c.box.length,
  };
  Map<String, double> balances() => {
    for (final a in store.box<Account>(HiveDataStore.accountBoxName).values)
      a.id: a.balance,
  };
  Box<Transaction> transactions() =>
      store.box<Transaction>(HiveDataStore.transactionBoxName);

  test('into an empty account: everything comes back, balances too', () async {
    final before = counts();
    final balancesBefore = balances();
    await store.openSession('bob');
    expect(counts().values.every((n) => n == 0), isTrue);

    final importer = container().read(backupImporterProvider);
    final plan = importer.plan(backup);
    expect(plan.count, before.values.reduce((a, b) => a + b));
    expect(plan.currency?.code, isNotNull, reason: 'bob has no currency');
    await importer.restore(plan);

    expect(counts(), before);
    expect(balances(), balancesBefore);
    expect(
      store
          .box<dynamic>(HiveDataStore.defaultCurrencyBoxName)
          .get(HiveDataStore.defaultCurrencyKey),
      isA<Currency>(),
    );
  });

  test('only adds what is missing, never changes what is here', () async {
    // Two transactions deleted by mistake, one account renamed since.
    final lost = transactions().values.take(2).map((t) => t.id).toSet();
    for (final key in transactions().keys.take(2).toList()) {
      await transactions().delete(key);
    }
    final accounts = store.box<Account>(HiveDataStore.accountBoxName);
    final key = accounts.keys.first;
    await accounts.put(key, accounts.get(key)!.copyWith(name: 'Renamed'));
    final countBefore = transactions().length;

    final importer = container().read(backupImporterProvider);
    final plan = importer.plan(backup);
    expect(plan.count, 2);
    expect(plan.countOf('transactions'), 2);
    expect(plan.currency, isNull, reason: 'a currency is already set');
    await importer.restore(plan);

    expect(transactions().length, countBefore + 2);
    expect(transactions().values.map((t) => t.id), containsAll(lost));
    expect(accounts.get(key)!.name, 'Renamed');

    // Restoring the same file again finds nothing missing.
    expect(importer.plan(backup).isEmpty, isTrue);
  });

  test('unreadable records are left out and counted', () async {
    await store.openSession('bob');
    final json = jsonDecode(backup) as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    data['transactions'] = [
      ...data['transactions'] as List,
      {'id': 'broken'},
      'not a record',
    ];
    final plan = container()
        .read(backupImporterProvider)
        .plan(jsonEncode(json));
    expect(plan.unreadable, 2);
    expect(plan.countOf('transactions'), greaterThan(0));
  });

  group('files that are not exports', () {
    BackupFileProblem problemOf(String text) {
      try {
        container().read(backupImporterProvider).plan(text);
      } on BackupFileException catch (e) {
        return e.problem;
      }
      fail('accepted: $text');
    }

    test('not JSON, or not from Matumizi', () {
      expect(problemOf('hello'), BackupFileProblem.notAnExport);
      expect(problemOf('[1, 2]'), BackupFileProblem.notAnExport);
      expect(
        problemOf('{"app": "Other", "format": 1, "data": {}}'),
        BackupFileProblem.notAnExport,
      );
    });

    test('from a newer version', () {
      final json = jsonDecode(backup) as Map<String, dynamic>;
      json['format'] = BackupFormat.version + 1;
      expect(problemOf(jsonEncode(json)), BackupFileProblem.newerVersion);
    });
  });

  group('Restore from an export (Settings)', () {
    Widget app(String? picked) => ProviderScope(
      overrides: [
        ...overrides,
        pickBackupFileProvider.overrideWithValue(() async => picked),
      ],
      child: ToastificationWrapper(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: RestoreDataTile()),
        ),
      ),
    );

    Future<void> tapRestore(WidgetTester tester) async {
      await tester.tap(find.text('Restaurer depuis un export'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks first, then adds back the missing data', (tester) async {
      final key = transactions().keys.first;
      final lost = transactions().get(key)!.id;
      await tester.runAsync(() => transactions().delete(key));

      await tester.pumpWidget(app(backup));
      // Started in real time: the restore that follows writes to disk.
      await tester.runAsync(() async {
        await tester.tap(find.text('Restaurer depuis un export'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.text('Restaurer ces données ?'), findsOneWidget);
      expect(find.textContaining('1 élément manquant'), findsOneWidget);

      await tester.tap(find.text('Restaurer'));
      // The restore writes to disk: real time for Hive, frames for the app.
      for (var i = 0; i < 200; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        if (find.text('1 élément restauré.').evaluate().isNotEmpty) break;
      }
      expect(find.text('1 élément restauré.'), findsOneWidget);
      expect(transactions().values.map((t) => t.id), contains(lost));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Restaurer ces données ?'), findsNothing);
      // Shown from real time, so its closing timer is real too: closed here,
      // not to linger into the next tests.
      toastification.dismissAll(delayForAnimation: false);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('nothing missing: says so, no dialog', (tester) async {
      await tester.pumpWidget(app(backup));
      await tapRestore(tester);
      expect(find.text('Restaurer ces données ?'), findsNothing);
      expect(find.textContaining('Rien à restaurer'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('another file: says it is not an export', (tester) async {
      await tester.pumpWidget(app('{"hello": 1}'));
      await tapRestore(tester);
      expect(find.text("Ce fichier n'est pas un export Matumizi."), findsOne);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('cancelled picker: nothing happens', (tester) async {
      await tester.pumpWidget(app(null));
      await tapRestore(tester);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
