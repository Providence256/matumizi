import 'package:expense_tracker/core/application/exchange_rate_service.dart';
import 'package:expense_tracker/core/utils/convert_currency_helper.dart';
import 'package:expense_tracker/features/budget/data/budget_repository.dart';
import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/features/budget/domain/budget_form_data.dart';
import 'package:expense_tracker/features/budget/domain/budget_progress.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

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
      final now = DateTime.now();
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

class BudgetFormController extends StateNotifier<BudgetFormData> {
  BudgetFormController(super.initialState);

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

/// Keyed by the budget being edited, or null for a new one.
final budgetFormProvider = StateNotifierProvider.autoDispose
    .family<BudgetFormController, BudgetFormData, Budget?>((ref, budget) {
      if (budget != null) {
        return BudgetFormController(BudgetFormData.fromBudget(budget));
      }
      return BudgetFormController(
        BudgetFormData(currency: ref.read(defaultCurrencyProvider)),
      );
    });

class BudgetSaveNotifier extends StateNotifier<AsyncValue<void>> {
  BudgetSaveNotifier({
    required BudgetRepository repository,
    required String Function() generateId,
  }) : _repository = repository,
       _generateId = generateId,
       super(const AsyncValue.data(null));

  final BudgetRepository _repository;
  final String Function() _generateId;

  Future<void> save(BudgetFormData formData) async {
    if (!formData.isValid) {
      state = AsyncValue.error(formData.validationError!, StackTrace.current);
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final budget = formData.toBudget(
        formData.id ?? _generateId(),
        now: DateTime.now(),
      );
      await _repository.save(budget);
    });
  }

  Future<void> delete(Budget budget) => _repository.delete(budget.id);
}

final budgetSaveProvider =
    StateNotifierProvider.autoDispose<BudgetSaveNotifier, AsyncValue<void>>((
      ref,
    ) {
      return BudgetSaveNotifier(
        repository: ref.watch(budgetRepositoryProvider),
        generateId: () => const Uuid().v1(),
      );
    });
