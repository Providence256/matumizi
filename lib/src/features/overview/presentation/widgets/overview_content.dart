import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/report_widgets.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/overview_totals.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/statistics_card.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/categories_card.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

class OverviewContent extends StatelessWidget {
  const OverviewContent({
    super.key,
    required this.report,
    required this.style,
    required this.currency,
    required this.tabController,
  });

  final PeriodReport report;
  final ChartStyle style;
  final Currency currency;
  final TabController tabController;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      spacing: 20,
      children: [
        // Same height for both cards, even if one title wraps.
        OverviewTotals(report: report, currency: currency),
        SavingsRateLine(report: report, currency: currency),
        if (report.unconvertedCount > 0)
          Row(
            spacing: 8,
            children: [
              Icon(Iconsax.warning_2, size: 18, color: context.palette.caution),
              Expanded(
                child: Text(
                  context.l10n.transactionsNotCounted(report.unconvertedCount),
                  style: textTheme.titleSmall!.copyWith(
                    color: context.palette.caution,
                  ),
                ),
              ),
            ],
          ),
        StatisticsCard(report: report, currency: currency, style: style),
        CategoriesCard(
          report: report,
          currency: currency,
          tabController: tabController,
        ),
      ],
    );
  }
}
