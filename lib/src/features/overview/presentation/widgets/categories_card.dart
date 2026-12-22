import 'package:matumizi/src/common_widgets/segmented_pill.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/category_breakdown_list.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/report_widgets.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/overview_section_card.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Income or expenses by category: a donut and a list, one tab each.
///
/// Rebuilt on tab change; a plain Column instead of a TabBarView so the
/// list takes its natural height inside the scroll view.
class CategoriesCard extends StatelessWidget {
  const CategoriesCard({
    super.key,
    required this.report,
    required this.currency,
    required this.tabController,
  });

  final PeriodReport report;
  final Currency currency;
  final TabController tabController;

  @override
  Widget build(BuildContext context) {
    final single = report.isSingleMonth;
    return ListenableBuilder(
      listenable: tabController,
      builder: (context, _) {
        final income = tabController.index == 0;
        final totals = income
            ? report.incomeByCategory
            : report.expenseByCategory;
        final l10n = context.l10n;
        return OverviewSectionCard(
          children: [
            Text(l10n.byCategory, style: context.textStyles.itemTitle),
            SegmentedPill(
              values: const [0, 1],
              selected: tabController.index,
              label: (i) => i == 0 ? l10n.income : l10n.expenses,
              onChanged: (i) => tabController.animateTo(i),
            ),
            CategoryDonut(
              totals: totals,
              total: income ? report.income : report.expense,
              currency: currency,
            ),
            CategoryBreakdownList(
              totals: totals,
              currency: currency,
              emptyText: switch ((income, single)) {
                (true, true) => l10n.noIncomeThisMonth,
                (false, true) => l10n.noExpensesThisMonth,
                (true, false) => l10n.noIncomeInPeriod,
                (false, false) => l10n.noExpensesInPeriod,
              },
            ),
          ],
        );
      },
    );
  }
}
