import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/chart_series.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:matumizi/src/utils/money_format.dart';

/// Income and expense bars side by side, per week or per month.
class PeriodBarChart extends StatelessWidget {
  const PeriodBarChart({
    super.key,
    required this.series,
    required this.currency,
    required this.grown,
  });

  final ChartSeries series;
  final Currency currency;

  /// False: every bar at zero, the start of the animation.
  final bool grown;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Behind each bar, its full height: a soft capsule the bar fills.
    final track = palette.chartTrack;
    final many = series.many;
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: series.maxY,
        minY: 0,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => palette.chartTooltip,
            tooltipBorderRadius: BorderRadius.circular(10),
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem(
                  MoneyFormat.format(rod.toY, currency),
                  context.textStyles.chartTooltip,
                ),
          ),
        ),
        titlesData: chartTitles(context, series, currency),
        gridData: chartGrid(context, series),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < series.labels.length; i++)
            BarChartGroupData(
              x: i,
              barsSpace: many ? 3 : 6,
              barRods: [
                _rod(
                  grown ? series.incomes[i] : 0,
                  palette.chartIncome,
                  many,
                  track,
                ),
                _rod(
                  grown ? series.expenses[i] : 0,
                  palette.chartExpense,
                  many,
                  track,
                ),
              ],
            ),
        ],
      ),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
  }

  /// A bar rounded at the top, slightly lighter at its foot, over a
  /// [track] capsule of the chart's full height.
  BarChartRodData _rod(double value, Color color, bool thin, Color track) {
    final width = thin ? 8.0 : 14.0;
    return BarChartRodData(
      toY: value,
      width: width,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color, color.withValues(alpha: 0.7)],
      ),
      borderRadius: BorderRadius.circular(width / 2),
      backDrawRodData: BackgroundBarChartRodData(
        show: true,
        toY: series.maxY,
        color: track,
      ),
    );
  }
}
