import 'package:matumizi/src/features/overview/domain/month_summary.dart';

/// How many months the Overview covers, ending with the selected month.
enum OverviewPeriod {
  month(1),
  threeMonths(3),
  sixMonths(6),
  year(12);

  const OverviewPeriod(this.months);

  final int months;
}

/// How the Overview draws income and expenses.
enum ChartStyle { bars, line, pie }

/// Totals of several consecutive months, in the default currency.
class PeriodReport {
  PeriodReport(this.months)
    : assert(months.isNotEmpty),
      income = months.fold(0, (sum, m) => sum + m.income),
      expense = months.fold(0, (sum, m) => sum + m.expense),
      unconvertedCount = months.fold(0, (sum, m) => sum + m.unconvertedCount);

  /// Oldest first.
  final List<MonthSummary> months;
  final double income;
  final double expense;
  final int unconvertedCount;

  DateTime get firstMonth => months.first.month;
  DateTime get lastMonth => months.last.month;
  bool get isSingleMonth => months.length == 1;
  double get net => income - expense;

  /// Last day of the period.
  DateTime get lastDay =>
      DateTime(lastMonth.year, lastMonth.month, months.last.daysInMonth);

  /// Sorted from biggest to smallest, shares of the whole period.
  late final List<CategoryTotal> incomeByCategory = _merge(
    months.map((m) => m.incomeByCategory),
    income,
  );
  late final List<CategoryTotal> expenseByCategory = _merge(
    months.map((m) => m.expenseByCategory),
    expense,
  );

  static List<CategoryTotal> _merge(
    Iterable<List<CategoryTotal>> perMonth,
    double grandTotal,
  ) {
    final totals = <String, double>{};
    for (final month in perMonth) {
      for (final total in month) {
        totals.update(
          total.categoryId,
          (sum) => sum + total.amount,
          ifAbsent: () => total.amount,
        );
      }
    }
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
