import 'package:expense_tracker/core/data/exchange_rate/local_repository/exchange_rate_local_repository.dart';
import 'package:expense_tracker/core/utils/convert_currency_helper.dart';
import 'package:expense_tracker/features/budget/data/budget_repository.dart';
import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/features/budget/domain/budget_alerts.dart';
import 'package:expense_tracker/features/settings/data/notification_settings.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/service/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifies the user when a saved transaction pushes a budget to 80% or
/// over its limit.
class BudgetAlertService {
  BudgetAlertService({
    required List<Budget> Function() budgets,
    required Map<String, double> Function() rates,
    required Future<void> Function(BudgetAlert) notify,
    bool Function()? enabled,
    DateTime Function()? clock,
  }) : _budgets = budgets,
       _enabled = enabled ?? (() => true),
       _rates = rates,
       _notify = notify,
       _clock = clock ?? DateTime.now;

  final List<Budget> Function() _budgets;
  final Map<String, double> Function() _rates;
  final Future<void> Function(BudgetAlert) _notify;

  /// The user's "Budget alerts" setting, read at each check.
  final bool Function() _enabled;
  final DateTime Function() _clock;

  /// Compares the transactions before and after a save and notifies for
  /// every budget that crossed a threshold. Never throws: a failing alert
  /// must not make the save itself look failed.
  Future<List<BudgetAlert>> check({
    required List<Transaction> before,
    required List<Transaction> after,
  }) async {
    if (!_enabled()) return const [];
    try {
      final rates = _rates();
      final alerts = findBudgetAlerts(
        budgets: _budgets(),
        before: before,
        after: after,
        now: _clock(),
        convert: (t, to) => CurrencyConverter.convert(
          amount: t.amountInAccountCurr,
          rates: rates,
          from: t.accountCurrency.code,
          to: to.code,
        ),
      );
      for (final alert in alerts) {
        await _notify(alert);
      }
      return alerts;
    } catch (e) {
      debugPrint('Budget alert failed: $e');
      return const [];
    }
  }
}

final budgetAlertServiceProvider = Provider<BudgetAlertService>((ref) {
  final budgets = ref.watch(budgetRepositoryProvider);
  final rates = ref.watch(exchangeRateLocalRepositoryProvider);
  final notifications = ref.watch(notificationServiceProvider);

  return BudgetAlertService(
    budgets: budgets.getAll,
    // Cached rates only: an alert shouldn't wait on the network. Without
    // them, expenses in other currencies are simply not counted.
    rates: () => rates.getCachedRates()?.rates ?? const {},
    notify: notifications.showBudgetAlert,
    enabled: () => ref.read(notificationSettingsProvider).budgetAlerts,
  );
});
