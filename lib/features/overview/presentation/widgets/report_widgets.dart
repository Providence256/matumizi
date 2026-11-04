import 'dart:math' as math;

import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/overview/domain/month_summary.dart';
import 'package:expense_tracker/features/overview/domain/reports.dart';
import 'package:expense_tracker/features/overview/presentation/widgets/bar_chart_widget.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// "▲ +12% vs Sep" under a total. Spending more is bad news (red), earning
/// more is good news (green).
class MonthComparison extends StatelessWidget {
  const MonthComparison({
    super.key,
    required this.current,
    required this.previous,
    required this.previousMonth,
    required this.isExpense,
  });

  final double current;
  final double previous;
  final DateTime previousMonth;
  final bool isExpense;

  @override
  Widget build(BuildContext context) {
    final change = percentChange(current, previous);
    if (change == null) return const SizedBox.shrink();

    final up = change > 0;
    final good = isExpense ? !up : up;
    final color = change.round() == 0
        ? Colors.grey
        : good
        ? Colors.green.shade600
        : Colors.red.shade600;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Icon(
          up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          color: color,
          size: 18,
        ),
        Flexible(
          child: Text(
            context.l10n.vsMonth(
              formatPercent(change, signed: true),
              DateFormat.MMM().format(previousMonth),
            ),
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelMedium!.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// "You kept 18% of your income" / "You spent X more than you earned".
class SavingsRateLine extends StatelessWidget {
  const SavingsRateLine({
    super.key,
    required this.summary,
    required this.currency,
  });

  final MonthSummary summary;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final rate = savingsRate(summary);
    if (rate == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final kept = rate >= 0;

    return Row(
      spacing: 8,
      children: [
        Icon(
          kept ? Icons.savings_outlined : Icons.trending_down,
          size: 18,
          color: kept ? Colors.green.shade600 : Colors.red.shade600,
        ),
        Expanded(
          child: Text(
            kept
                ? l10n.keptShare(formatPercent(rate))
                : l10n.overspent(MoneyFormat.format(-summary.net, currency)),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}

/// Share of each category as a ring, the biggest five and "Other", with
/// the total in the middle.
class CategoryDonut extends ConsumerWidget {
  const CategoryDonut({
    super.key,
    required this.totals,
    required this.total,
    required this.currency,
  });

  final List<CategoryTotal> totals;
  final double total;
  final Currency currency;

  static const maxSlices = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (totals.isEmpty) return const SizedBox.shrink();

    final shown = totals.take(maxSlices).toList();
    final otherShare = totals
        .skip(maxSlices)
        .fold<double>(0, (sum, t) => sum + t.share);
    final scheme = Theme.of(context).colorScheme;

    final sections = [
      for (final t in shown)
        PieChartSectionData(
          value: t.share,
          color:
              (ref.watch(categoryByIdProvider(t.categoryId))?.iconColor ??
                      Colors.grey)
                  .readable(context),
          radius: 22,
          showTitle: false,
        ),
      if (otherShare > 0)
        PieChartSectionData(
          value: otherShare,
          color: scheme.outline,
          radius: 22,
          showTitle: false,
        ),
    ];

    return SizedBox(
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The ring turns into place as it appears.
          AnimatedValue(
            value: 1,
            duration: const Duration(milliseconds: 800),
            builder: (context, t) => Opacity(
              opacity: t,
              child: Transform.rotate(
                angle: (1 - t) * -1.2,
                child: Transform.scale(
                  scale: 0.8 + 0.2 * t,
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 62,
                      sectionsSpace: 2,
                      startDegreeOffset: -90,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 110,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                MoneyFormat.format(total, currency),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Income vs expenses for each of the last months, and the average spend.
class MonthTrendChart extends StatelessWidget {
  const MonthTrendChart({
    super.key,
    required this.months,
    required this.currency,
  });

  final List<MonthSummary> months;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final axisStyle = textTheme.titleSmall!.copyWith(color: Colors.grey);
    final maxValue = months.fold<double>(
      0,
      (m, s) => math.max(m, math.max(s.income, s.expense)),
    );
    final maxY = maxValue <= 0 ? 100.0 : maxValue * 1.15;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(context.l10n.lastSixMonths, style: textTheme.titleMedium),
        SizedBox(
          height: 180,
          // Fixed-size axis labels (see BarChartWidget).
          child: MediaQuery.withNoTextScaling(
            // The bars rise when the chart appears (see BarChartWidget).
            child: GrowIn(
              builder: (context, grown) => BarChart(
                swapAnimationDuration: const Duration(milliseconds: 700),
                swapAnimationCurve: Curves.easeOutCubic,
                BarChartData(
                  maxY: maxY,
                  minY: 0,
                  alignment: BarChartAlignment.spaceAround,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          BarTooltipItem(
                            MoneyFormat.format(rod.toY, currency),
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    topTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 26,
                        getTitlesWidget: (value, meta) => SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              DateFormat.MMM().format(
                                months[value.toInt()].month,
                              ),
                              maxLines: 1,
                              style: axisStyle.copyWith(fontSize: 11),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < months.length; i++)
                      BarChartGroupData(
                        x: i,
                        barsSpace: 4,
                        barRods: [
                          _rod(
                            grown ? months[i].income : 0,
                            BarChartWidget.incomeColor,
                          ),
                          _rod(
                            grown ? months[i].expense : 0,
                            BarChartWidget.expenseColor,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Text(
          context.l10n.averageSpending(
            MoneyFormat.format(averageExpense(months), currency),
          ),
          style: textTheme.titleSmall,
        ),
      ],
    );
  }

  BarChartRodData _rod(double value, Color color) => BarChartRodData(
    toY: value,
    color: color,
    width: 9,
    borderRadius: BorderRadius.circular(3),
  );
}
