import 'package:matumizi/src/features/overview/domain/month_summary.dart';

/// Change from [previous] to [current], in percent; null when there is
/// nothing to compare with (previous month empty).
double? percentChange(double current, double previous) {
  if (previous == 0) return null;
  return (current - previous) / previous.abs() * 100;
}

/// Share of the income kept (income − expenses), in percent; null without
/// income. Negative when more was spent than earned.
double? savingsRate({required double income, required double expense}) {
  if (income == 0) return null;
  return (income - expense) / income * 100;
}

/// Mean monthly spending over [months], ignoring months with no activity at
/// all (before the user started using the app).
double averageExpense(List<MonthSummary> months) {
  final active = months.where((m) => !m.isEmpty).toList();
  if (active.isEmpty) return 0;
  return active.fold<double>(0, (sum, m) => sum + m.expense) / active.length;
}

/// The [count] months ending with [lastMonth], oldest first.
List<DateTime> monthsEndingAt(DateTime lastMonth, {int count = 6}) => [
  for (var i = count - 1; i >= 0; i--)
    DateTime(lastMonth.year, lastMonth.month - i),
];
