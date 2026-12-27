import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/overview_total_tile.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/utils/large_text.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// Total income and total expenses, side by side, the same height (one
/// under the other with large text).
class OverviewTotals extends StatelessWidget {
  const OverviewTotals({
    super.key,
    required this.report,
    required this.currency,
  });

  final PeriodReport report;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    String format(double v) => MoneyFormat.format(v, currency);
    final boxes = [
      OverviewTotalTile(
        label: context.l10n.overviewTotalIncome,
        icon: Iconsax.arrow_down,
        // The brand purple, brighter in dark mode (readable on its badge).
        color: context.theme.colorScheme.primary,
        value: report.income,
        format: format,
      ),
      OverviewTotalTile(
        label: context.l10n.overviewTotalExpenses,
        icon: Iconsax.arrow_up_3,
        color: context.palette.accent,
        value: report.expense,
        format: format,
      ),
    ];
    // Large text: one under the other, or "Dépenses totales" would be cut
    // in the middle of a word.
    if (context.hasLargeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: boxes,
      );
    }
    return IntrinsicHeight(
      child: Row(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final box in boxes) Expanded(child: box)],
      ),
    );
  }
}
