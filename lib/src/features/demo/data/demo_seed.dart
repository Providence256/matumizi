// Only the clock: the package's deprecated top-level now() would clash
// with the constructor's parameter.
import 'package:clock/clock.dart' show clock;
import 'package:flutter/material.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/category/domain/default_categories.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/debts/data/debts_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/demo/data/demo_texts.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/reminder/data/reminder_repository.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transfer/data/transfer_repository.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

part 'demo_plans.dart';
part 'demo_transactions.dart';

/// Fills the signed-in user's boxes with the demo mode's data: what a user
/// in the DRC would have after two months, in francs and dollars, dated
/// from [now] so the screens always look current.
class DemoSeed {
  DemoSeed(this._store, this._l10n, {DateTime? now})
    : _now = now ?? clock.now(),
      _texts = DemoTexts.of(_l10n.localeName);

  final HiveDataStore _store;
  final AppLocalizations _l10n;
  final DemoTexts _texts;
  final DateTime _now;

  static final usd = Currency(
    code: 'USD',
    name: 'United States Dollar',
    symbol: r'$',
    flag: '🇺🇸',
  );
  static final cdf = Currency(
    code: 'CDF',
    name: 'Congolese Franc',
    symbol: 'CDF',
    flag: '🇨🇩',
  );

  DateTime _day(int daysAgo, [int hour = 10]) =>
      DateTime(_now.year, _now.month, _now.day - daysAgo, hour);

  /// The next 5th of a month, after today.
  DateTime get _nextFifth {
    final thisMonth = DateTime(_now.year, _now.month, 5);
    return _now.isBefore(thisMonth)
        ? thisMonth
        : DateTime(_now.year, _now.month + 1, 5);
  }

  /// Days since the [day]-th of this month (negative: still to come) and
  /// of the month before.
  int _since(int day, {int monthsAgo = 0}) => DateTime(
    _now.year,
    _now.month,
    _now.day,
  ).difference(DateTime(_now.year, _now.month - monthsAgo, day)).inDays;

  /// Empties the user's boxes, then writes the demo data.
  Future<void> reset() async {
    await _clear();
    await seed();
  }

  Future<void> _clear() async {
    await _store.box<Transaction>(HiveDataStore.transactionBoxName).clear();
    await _store.box<Category>(HiveDataStore.categoryBoxName).clear();
    await _store.box<Account>(HiveDataStore.accountBoxName).clear();
    await _store.box<Transfer>(HiveDataStore.transferBoxName).clear();
    await _store.box<Reminder>(HiveDataStore.reminderBoxName).clear();
    await _store.box<Budget>(HiveDataStore.budgetBoxName).clear();
    await _store
        .box<RecurringTransaction>(HiveDataStore.recurringBoxName)
        .clear();
    await _store.box<SavingsGoal>(HiveDataStore.goalBoxName).clear();
    await _store
        .box<GoalContribution>(HiveDataStore.goalContributionBoxName)
        .clear();
    await _store.box<Debt>(HiveDataStore.debtBoxName).clear();
    await _store.box<DebtPayment>(HiveDataStore.debtPaymentBoxName).clear();
  }

  Future<void> seed() async {
    await _store.setDefaultCurrency(usd);
    await _store.setDidAddFirstAccount(true);

    final categories = defaultCategories(_l10n);
    final categoryRepository = CategoryRepository(
      _store.box(HiveDataStore.categoryBoxName),
    );
    for (final category in categories) {
      await categoryRepository.addOrEditCategory(category);
    }
    String category(String title) =>
        categories.firstWhere((c) => c.title == title).id;

    final accounts = AccountRepository(
      _store.box(HiveDataStore.accountBoxName),
    );
    for (final account in _accounts) {
      await accounts.addEditAccount(account);
    }

    final transactions = _transactions(category);
    final transactionRepository = TransactionRepository(
      _store.box(HiveDataStore.transactionBoxName),
    );
    for (final transaction in transactions) {
      await transactionRepository.saveTransaction(transaction);
    }

    final transfer = Transfer(
      id: 'demo-transfer',
      fromAccountId: 'bank',
      toAccountId: 'mobile',
      fromCurrency: usd,
      toCurrency: cdf,
      amountFrom: 50,
      amountTo: 142500,
      date: _day(8, 17),
      comment: _texts.topUp,
    );
    await TransferRepository(
      _store.box(HiveDataStore.transferBoxName),
    ).saveTransfer(transfer);
    await accounts.recomputeBalances(transactions, [transfer]);

    await _seedPlans(category);
  }

  List<Account> get _accounts => [
    Account(
      id: 'bank',
      name: _texts.bank,
      currency: usd,
      balance: 1250,
      iconName: AppAssets.bank,
      iconColor: const Color(0xFF1E88E5),
      isDefault: true,
    ),
    Account(
      id: 'cash',
      name: _texts.cash,
      currency: cdf,
      balance: 420000,
      iconName: AppAssets.moneyCash,
      iconColor: const Color(0xFF43A047),
    ),
    Account(
      id: 'mobile',
      name: _texts.mobileMoney,
      currency: cdf,
      balance: 185000,
      iconName: AppAssets.phone,
      iconColor: const Color(0xFFFB8C00),
    ),
    Account(
      id: 'savings',
      name: _texts.savings,
      currency: usd,
      balance: 2400,
      iconName: AppAssets.piggyBank,
      iconColor: const Color(0xFF8E24AA),
    ),
  ];
}
