import 'dart:math' as math;

import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/overview/domain/month_summary.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Income vs expenses for each 7-day bucket of the month.
class BarChartWidget extends StatelessWidget {
  const BarChartWidget({
    super.key,
    required this.summary,
    required this.currency,
  });

  final MonthSummary summary;
  final Currency currency;

  static const incomeColor = AppColors.primaryColor;
  static const expenseColor = AppColors.secondaryColor;

  @override
  Widget build(BuildContext context) {
    final labels = summary.weekLabels;
    final maxY = _niceMax([...summary.weeklyIncome, ...summary.weeklyExpense]);
    final interval = maxY / 4;
    // Small, fixed-size axis labels: they share narrow slots ("15-21",
    // "100 €") and a large text setting made them wrap and overlap.
    final axisStyle = Theme.of(
      context,
    ).textTheme.titleSmall!.copyWith(color: Colors.grey, fontSize: 11);

    return SizedBox(
      height: 250,
      child: MediaQuery.withNoTextScaling(
        // Drawn from zero first, so the bars rise when the screen opens.
        child: GrowIn(
          builder: (context, grown) => BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              minY: 0,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      MoneyFormat.format(rod.toY, currency),
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 4,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            index >= 0 && index < labels.length
                                ? labels[index]
                                : '',
                            maxLines: 1,
                            style: axisStyle,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    interval: interval,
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
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withValues(alpha: 0.3),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              barGroups: [
                for (var i = 0; i < labels.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 8,
                    barRods: [
                      _rod(grown ? summary.weeklyIncome[i] : 0, incomeColor),
                      _rod(grown ? summary.weeklyExpense[i] : 0, expenseColor),
                    ],
                  ),
              ],
            ),
            swapAnimationDuration: const Duration(milliseconds: 700),
            swapAnimationCurve: Curves.easeOutCubic,
          ),
        ),
      ),
    );
  }

  BarChartRodData _rod(double value, Color color) => BarChartRodData(
    toY: value,
    color: color,
    width: 14,
    borderRadius: BorderRadius.circular(4),
  );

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
