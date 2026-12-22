import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Income against expenses as a ring, the net (what is left) in the middle.
class IncomeExpenseDonut extends StatelessWidget {
  const IncomeExpenseDonut({
    super.key,
    required this.report,
    required this.currency,
  });

  final PeriodReport report;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = report.income + report.expense;
    final empty = total <= 0;
    final net = report.net;

    PieChartSectionData section(double value, Color color, double t) =>
        PieChartSectionData(
          value: value,
          color: color,
          radius: 26,
          showTitle: !empty && t == 1 && value / total >= 0.08,
          title: empty ? '' : '${(value / total * 100).round()}%',
          titleStyle: context.textStyles.chartSlice,
        );

    return SizedBox(
      height: 250,
      child: MediaQuery.withNoTextScaling(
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
                    scale: 0.85 + 0.15 * t,
                    child: PieChart(
                      PieChartData(
                        centerSpaceRadius: 80,
                        sectionsSpace: empty ? 0 : 3,
                        startDegreeOffset: -90,
                        sections: empty
                            ? [
                                PieChartSectionData(
                                  value: 1,
                                  color: theme.colorScheme.outline.withValues(
                                    alpha: 0.25,
                                  ),
                                  radius: 26,
                                  showTitle: false,
                                ),
                              ]
                            : [
                                section(
                                  report.income,
                                  context.palette.chartIncome,
                                  t,
                                ),
                                section(
                                  report.expense,
                                  context.palette.chartExpense,
                                  t,
                                ),
                              ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 130,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Text(
                    context.l10n.chartNet,
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: context.palette.neutral,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedAmount(
                      value: net,
                      format: (v) =>
                          '${v > 0 ? '+' : ''}${MoneyFormat.format(v, currency)}',
                      style: theme.textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: net < 0 ? context.palette.dismiss : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
