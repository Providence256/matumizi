import 'package:matumizi/src/features/currency/domain/currency.dart';

enum BudgetPeriod {
  daily,
  weekly,
  monthly,
  yearly;

  /// The period containing [now], as [start, end) — `end` is exclusive.
  /// Weeks start on Monday.
  ({DateTime start, DateTime end}) rangeFor(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      daily => (start: today, end: DateTime(now.year, now.month, now.day + 1)),
      weekly => (
        start: DateTime(now.year, now.month, now.day - (now.weekday - 1)),
        end: DateTime(now.year, now.month, now.day - (now.weekday - 1) + 7),
      ),
      monthly => (
        start: DateTime(now.year, now.month),
        end: DateTime(now.year, now.month + 1),
      ),
      yearly => (start: DateTime(now.year), end: DateTime(now.year + 1)),
    };
  }
}

/// A spending limit that renews every [period].
class Budget {
  Budget({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.period,
    this.categoryIds = const [],
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Limit for one period, in [currency].
  final double amount;
  final Currency currency;
  final BudgetPeriod period;

  /// Expense categories counted by this budget. Empty means all expenses.
  final List<String> categoryIds;
  final DateTime createdAt;

  bool get coversAllExpenses => categoryIds.isEmpty;
}
