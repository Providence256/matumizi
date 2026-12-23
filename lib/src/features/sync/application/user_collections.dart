import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/sync/application/sync_service.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/sync/data/money_codecs.dart';
import 'package:matumizi/src/features/sync/data/planning_codecs.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// Every kind of data a user has, with its box and its codec: what the
/// cloud sync mirrors, and what the full export (features/backup) writes.
/// A new kind of data added here is synced and exported alike.
List<SyncCollection<dynamic>> userCollections(HiveDataStore dataStore) => [
  SyncCollection(
    UserSync.accounts,
    dataStore.box<Account>(HiveDataStore.accountBoxName),
    accountCodec,
  ),
  SyncCollection(
    UserSync.categories,
    dataStore.box<Category>(HiveDataStore.categoryBoxName),
    categoryCodec,
  ),
  SyncCollection(
    UserSync.transactions,
    dataStore.box<Transaction>(HiveDataStore.transactionBoxName),
    transactionCodec,
  ),
  SyncCollection(
    UserSync.transfers,
    dataStore.box<Transfer>(HiveDataStore.transferBoxName),
    transferCodec,
  ),
  SyncCollection(
    UserSync.budgets,
    dataStore.box<Budget>(HiveDataStore.budgetBoxName),
    budgetCodec,
  ),
  SyncCollection(
    UserSync.reminders,
    dataStore.box<Reminder>(HiveDataStore.reminderBoxName),
    reminderCodec,
  ),
  SyncCollection(
    UserSync.recurring,
    dataStore.box<RecurringTransaction>(HiveDataStore.recurringBoxName),
    recurringCodec,
  ),
  SyncCollection(
    UserSync.goals,
    dataStore.box<SavingsGoal>(HiveDataStore.goalBoxName),
    goalCodec,
  ),
  SyncCollection(
    UserSync.goalContributions,
    dataStore.box<GoalContribution>(HiveDataStore.goalContributionBoxName),
    goalContributionCodec,
  ),
  SyncCollection(
    UserSync.debts,
    dataStore.box<Debt>(HiveDataStore.debtBoxName),
    debtCodec,
  ),
  SyncCollection(
    UserSync.debtPayments,
    dataStore.box<DebtPayment>(HiveDataStore.debtPaymentBoxName),
    debtPaymentCodec,
  ),
];
