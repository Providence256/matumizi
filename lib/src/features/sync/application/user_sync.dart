import 'package:matumizi/src/exceptions/error_logger.dart';
import 'dart:async';

import 'package:matumizi/src/features/sync/data/remote_store.dart';
import 'package:matumizi/src/features/sync/data/money_codecs.dart';
import 'package:matumizi/src/features/sync/data/planning_codecs.dart';
import 'package:matumizi/src/features/sync/application/attachment_sync.dart';
import 'package:matumizi/src/features/sync/application/sync_failures.dart';
import 'package:matumizi/src/features/sync/application/sync_service.dart';
import 'package:matumizi/src/features/sync/application/settings_sync.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// Starts the cloud sync when a user's session opens and stops it when it
/// closes; also what must follow a sync (default categories, balances,
/// reminders).
class UserSync {
  UserSync({
    required this.dataStore,
    required this.remoteFor,
    required this.defaultCategories,
    this.onRemindersChanged,
    this.onRecurringChanged,
    this.attachments,
    SyncFailures? failures,
    this.logger = const ErrorLogger(),
  }) : failures = failures ?? SyncFailures(logger: logger);

  final HiveDataStore dataStore;
  final ErrorLogger logger;

  /// The user's cloud storage; null runs without sync (tests).
  final RemoteStore? Function(String uid) remoteFor;
  final List<Category> Function() defaultCategories;

  /// Reminders changed on another device: their notifications must be
  /// scheduled here too.
  final Future<void> Function()? onRemindersChanged;

  /// Series added or edited on another device may already be due here.
  final Future<void> Function()? onRecurringChanged;

  /// Receipt photos (Firebase Storage); null runs without (tests).
  final AttachmentSync? attachments;

  /// Where sync failures go; the app listens to its problems.
  final SyncFailures failures;

  /// How long sign-in waits for the cloud before showing the (local) data.
  static const initialSyncTimeout = Duration(seconds: 8);

  /// Same, for an account that existed before this sign-in: its data is in
  /// the cloud, and showing the setup screens instead would be wrong. A
  /// phone's first connection to the database can be slow.
  static const existingUserSyncTimeout = Duration(seconds: 20);

  static const accounts = 'accounts';
  static const categories = 'categories';
  static const transactions = 'transactions';
  static const transfers = 'transfers';
  static const budgets = 'budgets';
  static const reminders = 'reminders';
  static const recurring = 'recurring';
  static const goals = 'goals';
  static const goalContributions = 'goalContributions';
  static const debts = 'debts';
  static const debtPayments = 'debtPayments';

  SyncService? _service;

  /// Runs with [uid]'s boxes open, before the app shows their data.
  /// [existingUser]: waits longer for the data already in the cloud.
  Future<void> open(String uid, {bool existingUser = false}) async {
    final remote = remoteFor(uid);
    if (remote == null) {
      await _seedCategoriesIfEmpty(uid);
      return;
    }

    final service = SyncService(
      remote: remote,
      collections: [
        SyncCollection(
          accounts,
          dataStore.box<Account>(HiveDataStore.accountBoxName),
          accountCodec,
        ),
        SyncCollection(
          categories,
          dataStore.box<Category>(HiveDataStore.categoryBoxName),
          categoryCodec,
        ),
        SyncCollection(
          transactions,
          dataStore.box<Transaction>(HiveDataStore.transactionBoxName),
          transactionCodec,
        ),
        SyncCollection(
          transfers,
          dataStore.box<Transfer>(HiveDataStore.transferBoxName),
          transferCodec,
        ),
        SyncCollection(
          budgets,
          dataStore.box<Budget>(HiveDataStore.budgetBoxName),
          budgetCodec,
        ),
        SyncCollection(
          reminders,
          dataStore.box<Reminder>(HiveDataStore.reminderBoxName),
          reminderCodec,
        ),
        SyncCollection(
          recurring,
          dataStore.box<RecurringTransaction>(HiveDataStore.recurringBoxName),
          recurringCodec,
        ),
        SyncCollection(
          goals,
          dataStore.box<SavingsGoal>(HiveDataStore.goalBoxName),
          goalCodec,
        ),
        SyncCollection(
          goalContributions,
          dataStore.box<GoalContribution>(
            HiveDataStore.goalContributionBoxName,
          ),
          goalContributionCodec,
        ),
        SyncCollection(
          debts,
          dataStore.box<Debt>(HiveDataStore.debtBoxName),
          debtCodec,
        ),
        SyncCollection(
          debtPayments,
          dataStore.box<DebtPayment>(HiveDataStore.debtPaymentBoxName),
          debtPaymentCodec,
        ),
      ],
      settings: SettingsSync(
        remote: remote,
        currencyBox: dataStore.box(HiveDataStore.defaultCurrencyBoxName),
        flags: dataStore.box<bool>(HiveDataStore.flagBoxName),
        currencyKey: HiveDataStore.defaultCurrencyKey,
        didAddFirstAccountKey: HiveDataStore.didAddFirstAccountKey,
        failures: failures,
      ),
      onRemoteChanges: (names) => _onRemoteChanges(uid, names),
      failures: failures,
    );
    _service = service..start();
    await attachments?.start(uid);

    // This phone already has the user's data from an earlier session (a
    // restart, not a first sign-in here): show it at once, the cloud
    // catches up in the background. Waiting would only delay the app,
    // up to the whole timeout when offline.
    if (_hasLocalData) {
      unawaited(
        service.initialSync.then((_) async {
          if (_service != service) return;
          await _seedCategoriesIfEmpty(uid);
          await _recomputeBalances(uid);
          await _markSetUpIfAccounts(uid);
        }),
      );
      return;
    }

    var reachedServer = true;
    await service.initialSync.timeout(
      existingUser ? existingUserSyncTimeout : initialSyncTimeout,
      onTimeout: () {
        reachedServer = false;
      },
    );
    if (reachedServer) {
      await _seedCategoriesIfEmpty(uid);
      await _recomputeBalances(uid);
      await _markSetUpIfAccounts(uid);
    } else {
      // Offline: the user's categories may still be in the cloud. Only
      // create the default ones once the server confirms there are none.
      unawaited(
        service.initialSync.then((_) async {
          if (_service != service) return;
          await _seedCategoriesIfEmpty(uid);
          await _markSetUpIfAccounts(uid);
        }),
      );
    }
  }

  /// Every collection a user has in the cloud.
  static const allCollections = [
    accounts,
    categories,
    transactions,
    transfers,
    budgets,
    reminders,
    recurring,
    goals,
    goalContributions,
    debts,
    debtPayments,
    SettingsSync.collection,
  ];

  /// Erases [uid]'s cloud data. Stop syncing first ([close]): otherwise the
  /// local copy would be uploaded again.
  /// Firestore first: offline, it fails at once, before anything is
  /// erased (Storage would only give up after its retries).
  Future<void> deleteCloudData(String uid) async {
    final remote = remoteFor(uid);
    if (remote == null) return;
    await remote.deleteAll(allCollections);
    await attachments?.deleteCloudFiles(uid);
  }

  Future<void> close() async {
    final service = _service;
    _service = null;
    await attachments?.stop();
    await service?.dispose();
  }

  bool _isCurrent(String uid) => dataStore.uid == uid;

  /// Categories are only created once the server has answered (from the
  /// cloud, or the defaults when it has none): having some means an
  /// earlier session already synced on this phone.
  bool get _hasLocalData =>
      dataStore.box<Category>(HiveDataStore.categoryBoxName).isNotEmpty;

  Future<void> _seedCategoriesIfEmpty(String uid) async {
    if (!_isCurrent(uid)) return;
    final box = dataStore.box<Category>(HiveDataStore.categoryBoxName);
    if (box.isEmpty) await box.addAll(defaultCategories());
  }

  Future<void> _onRemoteChanges(String uid, Set<String> names) async {
    if (!_isCurrent(uid)) return;
    if (names.any({accounts, transactions, transfers}.contains)) {
      await _recomputeBalances(uid);
    }
    if (names.contains(accounts)) await _markSetUpIfAccounts(uid);
    if (names.contains(reminders)) await onRemindersChanged?.call();
    if (names.contains(recurring)) await onRecurringChanged?.call();
  }

  /// Accounts arrived from the cloud but not the "setup done" flag (set on
  /// a phone that ran an older version): sets it here, which also sends it
  /// to the cloud for the next phones.
  Future<void> _markSetUpIfAccounts(String uid) async {
    if (!_isCurrent(uid)) return;
    final flags = dataStore.box<bool>(HiveDataStore.flagBoxName);
    final hasAccounts = dataStore
        .box<Account>(HiveDataStore.accountBoxName)
        .isNotEmpty;
    if (hasAccounts &&
        !(flags.get(HiveDataStore.didAddFirstAccountKey) ?? false)) {
      await flags.put(HiveDataStore.didAddFirstAccountKey, true);
    }
  }

  /// Balances aren't synced: rebuilt from opening balances, transactions
  /// and transfers, so edits from several devices add up correctly.
  Future<void> _recomputeBalances(String uid) async {
    if (!_isCurrent(uid)) return;
    await AccountRepository(
      dataStore.box<Account>(HiveDataStore.accountBoxName),
    ).recomputeBalances(
      dataStore.box<Transaction>(HiveDataStore.transactionBoxName).values,
      dataStore.box<Transfer>(HiveDataStore.transferBoxName).values,
    );
  }
}
