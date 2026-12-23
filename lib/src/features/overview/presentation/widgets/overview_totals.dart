import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/expense_income_container.dart';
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
    final boxes = [
      ExpenseIncomeContainer(
        text: context.l10n.overviewTotalIncome,
        icon: Iconsax.arrow_down,
        amount: MoneyFormat.format(report.income, currency),
        value: report.income,
        format: (v) => MoneyFormat.format(v, currency),
        bgColor: context.palette.brand,
      ),
      ExpenseIncomeContainer(
        text: context.l10n.overviewTotalExpenses,
        icon: Iconsax.arrow_up_3,
        amount: MoneyFormat.format(report.expense, currency),
        value: report.expense,
        format: (v) => MoneyFormat.format(v, currency),
        bgColor: context.palette.accent,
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
        spacing: 20,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final box in boxes) Expanded(child: box)],
      ),
    );
  }
}
