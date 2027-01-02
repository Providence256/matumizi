import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/backup/application/default_account_merge.dart';
import 'package:matumizi/src/features/backup/domain/backup_format.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/recurring/application/recurring_engine.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/sync/application/sync_service.dart';
import 'package:matumizi/src/features/sync/application/user_collections.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// What a restore would add: only what is missing. Records already here
/// (same id) keep their current version, so a restore never loses or
/// overwrites anything.
class RestorePlan {
  const RestorePlan({
    required this.missing,
    required this.currency,
    required this.unreadable,
    this.merge,
  });

  /// Records to add, by collection name, in the order of userCollections
  /// (accounts and categories before what refers to them).
  final Map<String, List<dynamic>> missing;

  /// The file's default currency, when none is set here.
  final Currency? currency;

  /// Records of the file that could not be read (left out).
  final int unreadable;

  /// The file's default account, merged into the one here (see
  /// [DefaultAccountMerge]).
  final DefaultAccountMerge? merge;

  int get count => missing.values.fold(0, (sum, list) => sum + list.length);

  int countOf(String collection) => missing[collection]?.length ?? 0;

  bool get isEmpty => count == 0 && currency == null && merge == null;
}

/// Restores an export file (see [BackupFormat]) into the open user's data.
class BackupImporter {
  BackupImporter({
    required List<SyncCollection<dynamic>> Function() collections,
    required Currency? Function() defaultCurrency,
    required Future<void> Function(Currency) setDefaultCurrency,
    required Iterable<Account> Function() accounts,
    required Future<void> Function(String accountId, double amount)
    addOpeningBalance,
    required Future<void> Function(String accountId) deleteAccount,
    required Future<void> Function() afterRestore,
  }) : _collections = collections,
       _accounts = accounts,
       _addOpeningBalance = addOpeningBalance,
       _deleteAccount = deleteAccount,
       _defaultCurrency = defaultCurrency,
       _setDefaultCurrency = setDefaultCurrency,
       _afterRestore = afterRestore;

  final List<SyncCollection<dynamic>> Function() _collections;
  final Currency? Function() _defaultCurrency;
  final Future<void> Function(Currency) _setDefaultCurrency;
  final Iterable<Account> Function() _accounts;
  final Future<void> Function(String accountId, double amount)
  _addOpeningBalance;
  final Future<void> Function(String accountId) _deleteAccount;

  /// Balances, reminders, recurring transactions: what follows new data.
  final Future<void> Function() _afterRestore;

  /// Reads [text] and works out what is missing. Throws
  /// [BackupFileException] if it is not a readable export.
  RestorePlan plan(String text) {
    final content = BackupFormat.read(text);
    final (data, merge) = DefaultAccountMerge.prepare(
      content.data,
      _accounts(),
    );
    var unreadable = 0;
    final missing = <String, List<dynamic>>{};
    for (final collection in _collections()) {
      final records = data[collection.name];
      if (records == null) continue;
      final values = collection.missingFrom(
        records,
        onUnreadable: () => unreadable++,
      );
      if (values.isNotEmpty) missing[collection.name] = values;
    }

    // The file's default account unreadable: nothing to merge into.
    final keepId = merge?.keepId;
    final keptComes = (missing[UserSync.accounts] ?? const []).any(
      (account) => (account as Account).id == keepId,
    );

    Currency? currency;
    final json = content.defaultCurrency;
    if (json != null && _defaultCurrency() == null) {
      try {
        currency = currencyFromJson(json);
      } catch (_) {
        unreadable++;
      }
    }
    return RestorePlan(
      missing: missing,
      currency: currency,
      unreadable: unreadable,
      merge: keptComes ? merge : null,
    );
  }

  /// Adds what [plan] found missing.
  Future<void> restore(RestorePlan plan) async {
    final currency = plan.currency;
    if (currency != null) await _setDefaultCurrency(currency);
    for (final collection in _collections()) {
      final values = plan.missing[collection.name];
      if (values != null) await collection.addAll(values);
    }
    final merge = plan.merge;
    if (merge != null) {
      for (final collection in _collections()) {
        await collection.rewriteAll(merge.pointToKept);
      }
      await _addOpeningBalance(merge.keepId, merge.openingBalance);
      await _deleteAccount(merge.dropId);
    }
    // The data is in by now: a failure here (a notification that can't be
    // scheduled) must not report the restore as failed. Balances are
    // rebuilt again at the next start anyway.
    try {
      await _afterRestore();
    } catch (e, st) {
      log('After restore', name: 'Backup', error: e, stackTrace: st);
    }
  }
}

final backupImporterProvider = Provider<BackupImporter>((ref) {
  final dataStore = ref.watch(dataStoreProvider);
  final currencyBox = dataStore.box<dynamic>(
    HiveDataStore.defaultCurrencyBoxName,
  );
  AccountRepository accounts() =>
      AccountRepository(dataStore.box<Account>(HiveDataStore.accountBoxName));
  return BackupImporter(
    collections: () => userCollections(dataStore),
    defaultCurrency: () =>
        currencyBox.get(HiveDataStore.defaultCurrencyKey) as Currency?,
    setDefaultCurrency: dataStore.setDefaultCurrency,
    accounts: () => dataStore.box<Account>(HiveDataStore.accountBoxName).values,
    addOpeningBalance: (id, amount) async {
      final account = accounts().getById(id);
      if (account == null) return;
      // Moving the balance moves the opening balance by the same amount.
      await accounts().addEditAccount(
        account.copyWith(balance: account.balance + amount),
      );
    },
    deleteAccount: (id) async {
      final account = accounts().getById(id);
      if (account != null) await accounts().deleteAccount(account);
    },
    afterRestore: () async {
      // Balances aren't stored: rebuilt with the restored transactions.
      await accounts().recomputeBalances(
        dataStore.box<Transaction>(HiveDataStore.transactionBoxName).values,
        dataStore.box<Transfer>(HiveDataStore.transferBoxName).values,
      );
      // Restored reminders ring again; restored series catch up.
      await ref
          .read(notificationServiceProvider)
          .rescheduleAll(
            dataStore.box<Reminder>(HiveDataStore.reminderBoxName).values,
          );
      await ref.read(recurringEngineProvider)?.run();
    },
  );
});
