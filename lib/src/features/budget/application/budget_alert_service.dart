import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/currency/data/exchange_rate_local_repository.dart';
import 'package:matumizi/src/utils/convert_currency_helper.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/domain/budget_alerts.dart';
import 'package:matumizi/src/features/settings/application/notification_settings_controller.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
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
    ErrorLogger logger = const ErrorLogger(),
  }) : _logger = logger,
       _budgets = budgets,
       _enabled = enabled ?? (() => true),
       _rates = rates,
       _notify = notify,
       _clock = clock ?? DateTime.now;

  final ErrorLogger _logger;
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
    } catch (e, st) {
      _logger.logError(e, st, message: 'Budget alert failed');
      return const [];
    }
  }
}

final budgetAlertServiceProvider = Provider<BudgetAlertService>((ref) {
  final budgets = ref.watch(budgetRepositoryProvider);
  final rates = ref.watch(exchangeRateLocalRepositoryProvider);
  final notifications = ref.watch(notificationServiceProvider);

  return BudgetAlertService(
    logger: ref.watch(errorLoggerProvider),
    budgets: budgets.getAll,
    // Cached rates only: an alert shouldn't wait on the network. Without
    // them, expenses in other currencies are simply not counted.
    rates: () => rates.getCachedRates()?.rates ?? const {},
    notify: notifications.showBudgetAlert,
    enabled: () => ref.read(notificationSettingsProvider).budgetAlerts,
  );
});
