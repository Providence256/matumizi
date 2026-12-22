import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

/// A budget that just reached the warning level or went over its limit.
class BudgetAlert {
  const BudgetAlert(this.progress);

  final BudgetProgress progress;

  Budget get budget => progress.budget;

  bool get isExceeded => progress.status == BudgetStatus.exceeded;

  String title(AppLocalizations l10n) => isExceeded
      ? l10n.budgetExceededTitle(budget.name)
      : l10n.budgetAlmostUsedTitle(budget.name);

  String body(AppLocalizations l10n) {
    final currency = budget.currency;
    final period = budget.period.inSentence(l10n);
    if (isExceeded) {
      return l10n.budgetExceededBody(
        MoneyFormat.format(-progress.remaining, currency),
        MoneyFormat.format(budget.amount, currency),
        period,
      );
    }
    return l10n.budgetAlmostUsedBody(
      (progress.ratio * 100).round(),
      period,
      MoneyFormat.format(progress.remaining, currency),
    );
  }
}

/// Budgets whose status got worse between [before] and [after] (the
/// transaction list around one save). Comparing both states means a budget
/// already over its limit doesn't alert again on every new expense.
List<BudgetAlert> findBudgetAlerts({
  required Iterable<Budget> budgets,
  required List<Transaction> before,
  required List<Transaction> after,
  required DateTime now,
  required double? Function(Transaction, Currency to) convert,
}) {
  final alerts = <BudgetAlert>[];
  for (final budget in budgets) {
    BudgetProgress progressOf(List<Transaction> transactions) =>
        BudgetProgress.compute(
          budget: budget,
          transactions: transactions,
          now: now,
          toBudgetCurrency: (t) => convert(t, budget.currency),
        );

    final previous = progressOf(before);
    final current = progressOf(after);
    // Enum order: onTrack < warning < exceeded.
    if (current.status.index > previous.status.index) {
      alerts.add(BudgetAlert(current));
    }
  }
  return alerts;
}
