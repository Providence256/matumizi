import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/domain/reports.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/bar_chart_widget.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/overview_section_card.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// The period chart, its legend and dates, and the average spending.
class StatisticsCard extends StatelessWidget {
  const StatisticsCard({
    super.key,
    required this.report,
    required this.currency,
    required this.style,
  });

  final PeriodReport report;
  final Currency currency;
  final ChartStyle style;

  @override
  Widget build(BuildContext context) {
    final single = report.isSingleMonth;
    return OverviewSectionCard(
      children: [
        // Title and dates, the legend beside (under, when narrow).
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.statistics,
                  style: context.textStyles.itemTitle,
                ),
                Text(
                  '${DateFormat.MMMd().format(report.firstMonth)} – '
                  '${DateFormat.MMMd().format(report.lastDay)}',
                  style: context.textStyles.itemMuted,
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                LegendDot(
                  color: context.palette.chartIncome,
                  label: context.l10n.income,
                ),
                LegendDot(
                  color: context.palette.chartExpense,
                  label: context.l10n.expenses,
                ),
              ],
            ),
          ],
        ),
        BarChartWidget(report: report, currency: currency, style: style),
        if (!single)
          Row(
            spacing: 8,
            children: [
              Icon(
                Iconsax.chart_1,
                size: 16,
                color: context.palette.chartExpense,
              ),
              Expanded(
                child: Text(
                  context.l10n.averageSpending(
                    MoneyFormat.format(averageExpense(report.months), currency),
                  ),
                  style: context.textStyles.itemMuted.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium!.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// A block of the Overview (chart, categories): a flat rounded card with a
/// thin outline, its parts spaced evenly.
