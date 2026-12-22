import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:matumizi/src/utils/money_format.dart';

/// What the bar and line charts draw: income and expenses per week for a
/// single month, per month otherwise, on a scale of round numbers.
class ChartSeries {
  ChartSeries._({
    required this.labels,
    required this.incomes,
    required this.expenses,
  }) : maxY = _niceMax([...incomes, ...expenses]);

  factory ChartSeries.of(PeriodReport report) {
    final single = report.isSingleMonth;
    final month = report.months.first;
    return ChartSeries._(
      labels: single
          ? month.weekLabels
          : [
              for (final m in report.months)
                // 12 months: the initial only ("J F M…"), "août sept." met.
                report.months.length > 6
                    ? DateFormat('MMMMM').format(m.month).toUpperCase()
                    : DateFormat.MMM().format(m.month),
            ],
      incomes: single
          ? month.weeklyIncome
          : [for (final m in report.months) m.income],
      expenses: single
          ? month.weeklyExpense
          : [for (final m in report.months) m.expense],
    );
  }

  final List<String> labels;
  final List<double> incomes;
  final List<double> expenses;
  final double maxY;

  /// Four steps up the value axis.
  double get interval => maxY / 4;

  /// Thinner bars when there are many: 12 months must fit a phone.
  bool get many => labels.length > 6;

  /// Rounds the biggest value up to 1, 2, 2.5 or 5 × 10ⁿ, so the four axis
  /// steps are round numbers. Empty months get a small default scale.
  static double _niceMax(List<double> values) {
    final max = values.fold<double>(0, math.max);
    if (max <= 0) return 100;

    final magnitude = math
        .pow(10, (math.log(max) / math.ln10).floor())
        .toDouble();
    for (final step in const [1.0, 2.0, 2.5, 5.0, 10.0]) {
      if (step * magnitude >= max) return step * magnitude;
    }
    return 10 * magnitude;
  }
}

/// Period labels below, amounts on the left.
FlTitlesData chartTitles(
  BuildContext context,
  ChartSeries series,
  Currency currency,
) {
  // Small, fixed-size axis labels: they share narrow slots ("15-21",
  // "100 €") and a large text setting made them wrap and overlap.
  final axisStyle = context.textStyles.chartAxis;
  final labels = series.labels;
  return FlTitlesData(
    show: true,
    rightTitles: const AxisTitles(),
    topTitles: const AxisTitles(),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 30,
        interval: 1,
        getTitlesWidget: (value, meta) {
          final index = value.round();
          // Lines call this between points too: only whole indexes.
          if (value != index || index < 0 || index >= labels.length) {
            return const SizedBox.shrink();
          }
          return SideTitleWidget(
            axisSide: meta.axisSide,
            space: 4,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(labels[index], maxLines: 1, style: axisStyle),
            ),
          );
        },
      ),
    ),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 44,
        interval: series.interval,
        getTitlesWidget: (value, meta) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            MoneyFormat.compact(value, currency),
            maxLines: 1,
            style: axisStyle,
          ),
        ),
      ),
    ),
  );
}

/// Dashed horizontal lines at each step of the value axis.
FlGridData chartGrid(BuildContext context, ChartSeries series) => FlGridData(
  show: true,
  drawVerticalLine: false,
  horizontalInterval: series.interval,
  getDrawingHorizontalLine: (value) => FlLine(
    color: context.palette.chartGrid,
    strokeWidth: 1,
    dashArray: const [4, 4],
  ),
);
