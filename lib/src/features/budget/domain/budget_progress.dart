import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

enum BudgetStatus { onTrack, warning, exceeded }

/// How much of a [Budget] has been spent in its current period.
class BudgetProgress {
  const BudgetProgress({
    required this.budget,
    required this.start,
    required this.end,
    required this.spent,
    required this.unconvertedCount,
  });

  /// From this share of the limit on, the budget is shown as "warning".
  static const warningRatio = 0.8;

  final Budget budget;
  final DateTime start;

  /// Exclusive.
  final DateTime end;
  final double spent;

  /// Matching expenses left out because they couldn't be converted.
  final int unconvertedCount;

  double get remaining => budget.amount - spent;

  /// Spent / limit. Can go above 1 when the budget is exceeded.
  double get ratio => budget.amount == 0 ? 0 : spent / budget.amount;

  BudgetStatus get status {
    if (spent > budget.amount) return BudgetStatus.exceeded;
    if (ratio >= warningRatio) return BudgetStatus.warning;
    return BudgetStatus.onTrack;
  }

  /// Days left in the period, today included.
  int daysLeft(DateTime now) {
    // Counted on UTC calendar dates: a local difference is an hour short
    // when the period contains a daylight-saving change.
    final today = DateTime.utc(now.year, now.month, now.day);
    return DateTime.utc(end.year, end.month, end.day).difference(today).inDays;
  }

  /// What can still be spent per day to stay within the limit.
  double dailyAllowance(DateTime now) {
    final days = daysLeft(now);
    if (remaining <= 0 || days <= 0) return 0;
    return remaining / days;
  }

  /// Share (0..1) of the period already elapsed: where spending "should" be
  /// if it were spread evenly.
  double elapsedFraction(DateTime now) {
    final total = end.difference(start).inSeconds;
    final elapsed = now.difference(start).inSeconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  /// [toBudgetCurrency] returns the transaction amount in the budget's
  /// currency, or null if it can't be converted.
  factory BudgetProgress.compute({
    required Budget budget,
    required Iterable<Transaction> transactions,
    required DateTime now,
    required double? Function(Transaction) toBudgetCurrency,
  }) {
    final range = budget.period.rangeFor(now);
    final categories = budget.categoryIds.toSet();
    var spent = 0.0;
    var unconverted = 0;

    for (final transaction in transactions) {
      if (transaction.type != TransactionType.expense) continue;
      if (transaction.date.isBefore(range.start) ||
          !transaction.date.isBefore(range.end)) {
        continue;
      }
      if (categories.isNotEmpty &&
          !categories.contains(transaction.categoryId)) {
        continue;
      }

      final amount = toBudgetCurrency(transaction);
      if (amount == null) {
        unconverted++;
      } else {
        spent += amount;
      }
    }

    return BudgetProgress(
      budget: budget,
      start: range.start,
      end: range.end,
      spent: spent,
      unconvertedCount: unconverted,
    );
  }
}
