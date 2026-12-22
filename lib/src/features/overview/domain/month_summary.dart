import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';

class CategoryTotal {
  const CategoryTotal({
    required this.categoryId,
    required this.amount,
    required this.share,
  });

  final String categoryId;
  final double amount;

  /// Fraction (0..1) of the income or expense total.
  final double share;
}

/// Income/expense totals of one calendar month, in the default currency.
class MonthSummary {
  const MonthSummary({
    required this.month,
    required this.income,
    required this.expense,
    required this.weeklyIncome,
    required this.weeklyExpense,
    required this.incomeByCategory,
    required this.expenseByCategory,
    required this.unconvertedCount,
  });

  /// First day of the month.
  final DateTime month;
  final double income;
  final double expense;

  /// One entry per 7-day bucket: days 1-7, 8-14, 15-21, 22-28, 29-end.
  final List<double> weeklyIncome;
  final List<double> weeklyExpense;

  /// Sorted from biggest to smallest.
  final List<CategoryTotal> incomeByCategory;
  final List<CategoryTotal> expenseByCategory;

  /// Transactions left out because they couldn't be converted to the
  /// default currency (no exchange rates available).
  final int unconvertedCount;

  double get net => income - expense;

  bool get isEmpty => income == 0 && expense == 0 && unconvertedCount == 0;

  int get daysInMonth => DateUtils.getDaysInMonth(month.year, month.month);

  /// "1-7", "8-14", ..., "29-31": labels matching the weekly buckets.
  List<String> get weekLabels => [
    for (var i = 0; i < weeklyIncome.length; i++)
      '${i * 7 + 1}-${(i * 7 + 7).clamp(1, daysInMonth)}',
  ];

  /// [toDefaultCurrency] returns the transaction amount in the default
  /// currency, or null if it can't be converted.
  factory MonthSummary.compute({
    required Iterable<Transaction> transactions,
    required DateTime month,
    required double? Function(Transaction) toDefaultCurrency,
  }) {
    final start = DateTime(month.year, month.month);
    final days = DateUtils.getDaysInMonth(start.year, start.month);
    final bucketCount = (days - 1) ~/ 7 + 1;

    final weeklyIncome = List<double>.filled(bucketCount, 0);
    final weeklyExpense = List<double>.filled(bucketCount, 0);
    final incomeByCategory = <String, double>{};
    final expenseByCategory = <String, double>{};
    var income = 0.0;
    var expense = 0.0;
    var unconverted = 0;

    for (final transaction in transactions) {
      final date = transaction.date;
      if (date.year != start.year || date.month != start.month) continue;

      final amount = toDefaultCurrency(transaction);
      if (amount == null) {
        unconverted++;
        continue;
      }

      final bucket = (date.day - 1) ~/ 7;
      if (transaction.type == TransactionType.income) {
        income += amount;
        weeklyIncome[bucket] += amount;
        incomeByCategory.update(
          transaction.categoryId,
          (total) => total + amount,
          ifAbsent: () => amount,
        );
      } else {
        expense += amount;
        weeklyExpense[bucket] += amount;
        expenseByCategory.update(
          transaction.categoryId,
          (total) => total + amount,
          ifAbsent: () => amount,
        );
      }
    }

    return MonthSummary(
      month: start,
      income: income,
      expense: expense,
      weeklyIncome: weeklyIncome,
      weeklyExpense: weeklyExpense,
      incomeByCategory: _sortedTotals(incomeByCategory, income),
      expenseByCategory: _sortedTotals(expenseByCategory, expense),
      unconvertedCount: unconverted,
    );
  }

  static List<CategoryTotal> _sortedTotals(
    Map<String, double> totals,
    double grandTotal,
  ) {
    final list = [
      for (final entry in totals.entries)
        CategoryTotal(
          categoryId: entry.key,
          amount: entry.value,
          share: grandTotal == 0 ? 0 : entry.value / grandTotal,
        ),
    ];
    list.sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }
}
