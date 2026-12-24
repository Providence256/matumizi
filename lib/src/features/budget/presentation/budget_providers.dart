import 'package:clock/clock.dart';
import 'dart:async';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/utils/convert_currency_helper.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/presentation/budget_form_data.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'budget_providers.g.dart';

/// Current-period progress of every budget.
final budgetProgressListProvider =
    Provider.autoDispose<AsyncValue<List<BudgetProgress>>>((ref) {
      final budgetsAsync = ref.watch(budgetListProvider);
      final transactionsAsync = ref.watch(transactionListProvider);
      // Cross rates work from any base, so the default currency's are enough
      // to convert between any two currencies.
      final defaultCurrency = ref.watch(defaultCurrencyProvider);
      final ratesAsync = ref.watch(exchangeRatesProvider(defaultCurrency.code));

      for (final async in [budgetsAsync, transactionsAsync]) {
        if (async.hasError) {
          return AsyncError(
            async.error!,
            async.stackTrace ?? StackTrace.current,
          );
        }
      }
      final budgets = budgetsAsync.value;
      final transactions = transactionsAsync.value;
      if (budgets == null || transactions == null) return const AsyncLoading();

      final needsRates = budgets.any(
        (b) =>
            transactions.any((t) => t.accountCurrency.code != b.currency.code),
      );
      if (needsRates && ratesAsync.isLoading) return const AsyncLoading();

      final rates = ratesAsync.value?.rates ?? const <String, double>{};
      final now = clock.now();
      return AsyncData([
        for (final budget in budgets)
          BudgetProgress.compute(
            budget: budget,
            transactions: transactions,
            now: now,
            toBudgetCurrency: (t) => CurrencyConverter.convert(
              amount: t.amountInAccountCurr,
              rates: rates,
              from: t.accountCurrency.code,
              to: budget.currency.code,
            ),
          ),
      ]);
    });

/// The add / edit budget form. Keyed by the budget being edited, or null
/// for a new one (which starts in the default currency).
@Riverpod(name: 'budgetFormProvider')
class BudgetFormController extends _$BudgetFormController {
  @override
  BudgetFormData build(Budget? budget) => budget != null
      ? BudgetFormData.fromBudget(budget)
      : BudgetFormData(currency: ref.read(defaultCurrencyProvider));

  void updateName(String name) => state = state.copyWith(name: name);

  void updateAmount(double? amount) => state = state.copyWith(amount: amount);

  void updateCurrency(Currency currency) =>
      state = state.copyWith(currency: currency);

  void updatePeriod(BudgetPeriod period) =>
      state = state.copyWith(period: period);

  void toggleCategory(String categoryId) {
    final ids = [...state.categoryIds];
    ids.contains(categoryId) ? ids.remove(categoryId) : ids.add(categoryId);
    state = state.copyWith(categoryIds: ids);
  }

  void selectAllExpenses() => state = state.copyWith(categoryIds: const []);
}

/// Saves and deletes budgets.
@Riverpod(name: 'budgetSaveProvider')
class BudgetSaveController extends _$BudgetSaveController {
  @override
  FutureOr<void> build() {}

  Future<void> save(BudgetFormData formData) async {
    if (!formData.isValid) {
      state = AsyncError(formData.validationError!, StackTrace.current);
      return;
    }
    final repository = ref.read(budgetRepositoryProvider);
    final analytics = ref.read(analyticsServiceProvider);
    final id = formData.id ?? ref.read(idGeneratorProvider)();
    final first = repository.getAll().isEmpty;

    state = const AsyncLoading();
    final budget = formData.toBudget(id, now: clock.now());
    final result = await AsyncValue.guard(() => repository.save(budget));
    if (ref.mounted) state = result;
    if (!result.hasError && formData.id == null) {
      analytics.track(AnalyticsEvent.budgetCreated(budget.period));
      if (first) analytics.track(AnalyticsEvent.firstBudgetCreated);
    }
  }

  Future<void> delete(Budget budget) =>
      ref.read(budgetRepositoryProvider).delete(budget.id);
}

/// All the monthly budgets added up, in the default currency: what Home
/// shows as "the month's budget".
class MonthlyBudgetTotal {
  const MonthlyBudgetTotal({
    required this.limit,
    required this.spent,
    required this.currency,
  });

  final double limit;
  final double spent;
  final Currency currency;

  double get ratio => limit == 0 ? 0 : spent / limit;

  bool get exceeded => spent > limit;
}

/// Null without any monthly budget. A budget in another currency is
/// converted; it is left out while its rate is unknown.
final monthlyBudgetTotalProvider = Provider.autoDispose<MonthlyBudgetTotal?>((
  ref,
) {
  final monthly = [
    for (final progress
        in ref.watch(budgetProgressListProvider).value ?? const [])
      if (progress.budget.period == BudgetPeriod.monthly) progress,
  ];
  if (monthly.isEmpty) return null;
  // A budget on all expenses already counts the category ones' spending:
  // adding those too would count the same expenses twice.
  final overall = [
    for (final progress in monthly)
      if (progress.budget.categoryIds.isEmpty) progress,
  ];
  final budgets = overall.isNotEmpty ? overall : monthly;

  final currency = ref.watch(defaultCurrencyProvider);
  final rates =
      ref.watch(exchangeRatesProvider(currency.code)).value?.rates ??
      const <String, double>{};
  double? convert(double amount, Currency from) => from.code == currency.code
      ? amount
      : CurrencyConverter.convert(
          amount: amount,
          rates: rates,
          from: from.code,
          to: currency.code,
        );

  var limit = 0.0;
  var spent = 0.0;
  for (final progress in budgets) {
    final budget = progress.budget;
    final budgetLimit = convert(budget.amount, budget.currency);
    final budgetSpent = convert(progress.spent, budget.currency);
    if (budgetLimit == null || budgetSpent == null) continue;
    limit += budgetLimit;
    spent += budgetSpent;
  }
  return MonthlyBudgetTotal(limit: limit, spent: spent, currency: currency);
});
