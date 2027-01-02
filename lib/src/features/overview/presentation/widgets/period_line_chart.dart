import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/chart_series.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:matumizi/src/utils/money_format.dart';

/// Income and expenses as two smooth lines, per week or per month.
class PeriodLineChart extends StatelessWidget {
  const PeriodLineChart({
    super.key,
    required this.series,
    required this.currency,
    required this.grown,
  });

  final ChartSeries series;
  final Currency currency;

  /// False: both lines flat at zero, the start of the animation.
  final bool grown;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final incomes = series.incomes;
    final expenses = series.expenses;
    return LineChart(
      LineChartData(
        maxY: series.maxY,
        minY: 0,
        minX: 0,
        maxX: math.max(series.labels.length - 1, 1).toDouble(),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => palette.chartTooltip,
            tooltipBorderRadius: BorderRadius.circular(10),
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  MoneyFormat.format(spot.y, currency),
                  context.textStyles.chartTooltip,
                ),
            ],
          ),
        ),
        titlesData: chartTitles(context, series, currency),
        gridData: chartGrid(context, series),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          _line(
            context,
            grown ? incomes : null,
            incomes.length,
            palette.chartIncome,
          ),
          _line(
            context,
            grown ? expenses : null,
            expenses.length,
            palette.chartExpense,
          ),
        ],
      ),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
  }

  /// A smooth line with a soft fill below it. [values] null: flat at zero,
  /// the starting point of the animation.
  LineChartBarData _line(
    BuildContext context,
    List<double>? values,
    int count,
    Color color,
  ) => LineChartBarData(
    spots: [
      for (var i = 0; i < count; i++)
        FlSpot(i.toDouble(), values == null ? 0 : values[i]),
    ],
    isCurved: true,
    preventCurveOverShooting: true,
    color: color,
    barWidth: 3,
    isStrokeCapRound: true,
    dotData: FlDotData(
      getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
        radius: 3.5,
        color: context.palette.onAccent,
        strokeWidth: 2,
        strokeColor: color,
      ),
    ),
    belowBarData: BarAreaData(
      show: true,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0.0)],
      ),
    ),
  );
}
