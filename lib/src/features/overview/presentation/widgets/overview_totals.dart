import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/expense_income_container.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// Total income and total expenses, side by side, the same height.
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
    return IntrinsicHeight(
      child: Row(
        spacing: 20,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ExpenseIncomeContainer(
              text: context.l10n.overviewTotalIncome,
              icon: Iconsax.arrow_down,
              amount: MoneyFormat.format(report.income, currency),
              value: report.income,
              format: (v) => MoneyFormat.format(v, currency),
              bgColor: context.palette.brand,
            ),
          ),
          Expanded(
            child: ExpenseIncomeContainer(
              text: context.l10n.overviewTotalExpenses,
              icon: Iconsax.arrow_up_3,
              amount: MoneyFormat.format(report.expense, currency),
              value: report.expense,
              format: (v) => MoneyFormat.format(v, currency),
              bgColor: context.palette.accent,
            ),
          ),
        ],
      ),
    );
  }
}
