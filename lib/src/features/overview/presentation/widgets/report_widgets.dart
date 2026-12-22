import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/overview/domain/month_summary.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/domain/reports.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "You kept 18% of your income" / "You spent X more than you earned".
class SavingsRateLine extends StatelessWidget {
  const SavingsRateLine({
    super.key,
    required this.report,
    required this.currency,
  });

  final PeriodReport report;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final rate = savingsRate(income: report.income, expense: report.expense);
    if (rate == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final kept = rate >= 0;

    return Row(
      spacing: 8,
      children: [
        Icon(
          kept ? Icons.savings_outlined : Icons.trending_down,
          size: 18,
          color: kept ? context.palette.income : context.palette.expense,
        ),
        Expanded(
          child: Text(
            kept
                ? l10n.keptShare(formatPercent(rate))
                : l10n.overspent(MoneyFormat.format(-report.net, currency)),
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
                      context.palette.neutral)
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
