import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/backup/application/backup_exporter.dart';
import 'package:matumizi/src/features/backup/application/backup_importer.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/demo/data/demo_seed.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/notifications/data/silent_notification_service.dart';
import 'package:matumizi/src/features/recurring/application/recurring_engine.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/sync/application/user_collections.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// A restore after the user deleted their account and signed up again:
/// setup made a new default account, the file holds the old one.
void main() {
  late Directory dir;
  late HiveDataStore store;
  late String backup;
  late double oldBankBalance;
  Box<Account> accounts() => store.box<Account>(HiveDataStore.accountBoxName);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('backup_default');
    store = HiveDataStore();
    await store.init(path: dir.path);
    await store.openSession('old-user');
    await DemoSeed(store, lookupAppLocalizations(const Locale('fr'))).reset();
    oldBankBalance = accounts().values.singleWhere((a) => a.isDefault).balance;
    backup = BackupExporter(
      collections: () => userCollections(store),
      defaultCurrency: store.getDefaultCurrency,
    ).export(appVersion: '1.0.0 (1)');
    // The account deleted, then a new sign-up.
    await store.openSession('new-user');
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  BackupImporter importer() {
    final container = ProviderContainer(
      overrides: [
        dataStoreProvider.overrideWithValue(store),
        notificationServiceProvider.overrideWithValue(
          SilentNotificationService(FlutterLocalNotificationsPlugin()),
        ),
        recurringEngineProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    return container.read(backupImporterProvider);
  }

  /// Setup's first account, with [opening], and one expense of 10 on it.
  Future<void> signUp({required Currency currency, double opening = 50}) async {
    await accounts().add(
      Account(
        id: 'new-main',
        name: 'Compte principal',
        currency: currency,
        balance: opening - 10,
        openingBalance: opening,
        iconName: 'money_bag',
        iconColor: const Color(0xFF7C3AED),
        isDefault: true,
      ),
    );
    await store
        .box<Transaction>(HiveDataStore.transactionBoxName)
        .add(
          Transaction(
            id: 'new-expense',
            categoryId: 'food',
            type: TransactionType.expense,
            date: DateTime(2026, 12, 30),
            accountId: 'new-main',
            accountCurrency: currency,
            amountInAccountCurr: 10,
          ),
        );
  }

  test('same currency: one default account, with both balances', () async {
    await signUp(currency: DemoSeed.usd);

    final restorer = importer();
    await restorer.restore(restorer.plan(backup));

    final defaults = accounts().values.where((a) => a.isDefault).toList();
    expect(defaults, hasLength(1));
    final kept = defaults.single;
    expect(kept.id, 'bank', reason: 'the account with the history stays');
    expect(accounts().values.map((a) => a.id), isNot(contains('new-main')));
    // Old balance, plus the new account's 50, minus its expense of 10.
    expect(kept.balance, closeTo(oldBankBalance + 40, 0.001));

    // Nothing points to the account that went.
    bool pointsToNew(String id) => id == 'new-main';
    final transactions = store
        .box<Transaction>(HiveDataStore.transactionBoxName)
        .values;
    expect(transactions.where((t) => pointsToNew(t.accountId)), isEmpty);
    expect(
      transactions.singleWhere((t) => t.id == 'new-expense').accountId,
      'bank',
    );
    final transfers = store.box<Transfer>(HiveDataStore.transferBoxName).values;
    expect(
      transfers.where(
        (t) => pointsToNew(t.fromAccountId) || pointsToNew(t.toAccountId),
      ),
      isEmpty,
    );
    final series = store
        .box<RecurringTransaction>(HiveDataStore.recurringBoxName)
        .values;
    expect(series.where((r) => pointsToNew(r.accountId)), isEmpty);

    // The same file again: nothing more to add, the balance stays.
    final again = importer().plan(backup);
    expect(again.isEmpty, isTrue);
    expect(again.merge, isNull);
  });

  test('another currency: both accounts, one default', () async {
    final euro = Currency(code: 'EUR', name: 'Euro', symbol: '€', flag: '🇪🇺');
    await signUp(currency: euro);

    final restorer = importer();
    final plan = restorer.plan(backup);
    expect(plan.merge, isNull);
    await restorer.restore(plan);

    final defaults = accounts().values.where((a) => a.isDefault).toList();
    expect(defaults.map((a) => a.id), ['new-main']);
    final bank = accounts().values.singleWhere((a) => a.id == 'bank');
    expect(bank.isDefault, isFalse);
    expect(bank.balance, closeTo(oldBankBalance, 0.001));
  });

  test(
    'no default account here yet: the file\'s comes back as it was',
    () async {
      final restorer = importer();
      final plan = restorer.plan(backup);
      expect(plan.merge, isNull);
      await restorer.restore(plan);

      final defaults = accounts().values.where((a) => a.isDefault).toList();
      expect(defaults.map((a) => a.id), ['bank']);
    },
  );
}
