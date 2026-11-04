import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/common/widgets/title_widget.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/overview/domain/month_summary.dart';
import 'package:expense_tracker/features/overview/presentation/overview_providers.dart';
import 'package:expense_tracker/features/overview/presentation/widgets/bar_chart_widget.dart';
import 'package:expense_tracker/features/overview/presentation/widgets/category_breakdown_list.dart';
import 'package:expense_tracker/features/overview/presentation/widgets/expense_income_container.dart';
import 'package:expense_tracker/features/overview/presentation/widgets/overview_title.dart';
import 'package:expense_tracker/features/overview/presentation/widgets/report_widgets.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class OverviewScreen extends ConsumerStatefulWidget {
  const OverviewScreen({super.key});

  @override
  ConsumerState<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends ConsumerState<OverviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    final summaryAsync = ref.watch(monthSummaryProvider(month));
    // The selected month and the 5 before: comparison and trend.
    final trend = ref.watch(monthTrendProvider(month)).value;
    final currency = ref.watch(defaultCurrencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.overviewTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          spacing: 20,
          children: [
            _MonthSelector(month: month),
            summaryAsync.when(
              data: (summary) => _OverviewContent(
                summary: summary,
                previous: trend == null ? null : trend[trend.length - 2],
                trend: trend,
                currency: currency,
                tabController: _tabController,
              ),
              error: (e, st) =>
                  Center(child: Text(errorMessage(e, context.l10n))),
              loading: () => const SkeletonOverview(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthSelector extends ConsumerWidget {
  const _MonthSelector({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final isCurrentMonth = month.year == now.year && month.month == now.month;

    void shift(int months) {
      ref.read(selectedMonthProvider.notifier).state = DateTime(
        month.year,
        month.month + months,
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => shift(-1),
          icon: const Icon(Iconsax.arrow_left_2),
        ),
        Expanded(
          child: Text(
            DateFormat.yMMMM().format(month),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton(
          // No future months: there is nothing to show yet.
          onPressed: isCurrentMonth ? null : () => shift(1),
          icon: const Icon(Iconsax.arrow_right_3),
        ),
      ],
    );
  }
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({
    required this.summary,
    required this.previous,
    required this.trend,
    required this.currency,
    required this.tabController,
  });

  final MonthSummary summary;

  /// The month before, to compare with (null while loading).
  final MonthSummary? previous;
  final List<MonthSummary>? trend;
  final Currency currency;
  final TabController tabController;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lastDay = DateTime(
      summary.month.year,
      summary.month.month,
      summary.daysInMonth,
    );

    return Column(
      spacing: 20,
      children: [
        Row(
          spacing: 20,
          children: [
            Expanded(
              child: ExpenseIncomeContainer(
                text: context.l10n.overviewTotalIncome,
                icon: Iconsax.arrow_down,
                amount: MoneyFormat.format(summary.income, currency),
                value: summary.income,
                format: (v) => MoneyFormat.format(v, currency),
                bgColor: AppColors.primaryColor,
                footer: previous == null
                    ? null
                    : MonthComparison(
                        current: summary.income,
                        previous: previous!.income,
                        previousMonth: previous!.month,
                        isExpense: false,
                      ),
              ),
            ),
            Expanded(
              child: ExpenseIncomeContainer(
                text: context.l10n.overviewTotalExpenses,
                icon: Iconsax.arrow_up_3,
                amount: MoneyFormat.format(summary.expense, currency),
                value: summary.expense,
                format: (v) => MoneyFormat.format(v, currency),
                bgColor: AppColors.secondaryColor,
                footer: previous == null
                    ? null
                    : MonthComparison(
                        current: summary.expense,
                        previous: previous!.expense,
                        previousMonth: previous!.month,
                        isExpense: true,
                      ),
              ),
            ),
          ],
        ),
        SavingsRateLine(summary: summary, currency: currency),
        if (summary.unconvertedCount > 0)
          Row(
            spacing: 8,
            children: [
              const Icon(Iconsax.warning_2, size: 18, color: Colors.orange),
              Expanded(
                child: Text(
                  context.l10n.transactionsNotCounted(summary.unconvertedCount),
                  style: textTheme.titleSmall!.copyWith(color: Colors.orange),
                ),
              ),
            ],
          ),
        TitleWidget(title: context.l10n.statistics),
        // Wrap: the legend moves under the dates on narrow screens.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          children: [
            Text(
              '${DateFormat.MMMd().format(summary.month)} - '
              '${DateFormat.MMMd().format(lastDay)}',
              style: textTheme.titleSmall,
            ),
            SizedBox(width: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                _LegendDot(
                  color: BarChartWidget.incomeColor,
                  label: context.l10n.income,
                ),
                _LegendDot(
                  color: BarChartWidget.expenseColor,
                  label: context.l10n.expenses,
                ),
              ],
            ),
          ],
        ),
        BarChartWidget(summary: summary, currency: currency),
        OverviewTitle(tabController: tabController),
        // Rebuilt on tab change; a plain Column instead of a TabBarView so the
        // list takes its natural height inside the scroll view.
        ListenableBuilder(
          listenable: tabController,
          builder: (context, _) {
            final income = tabController.index == 0;
            final totals = income
                ? summary.incomeByCategory
                : summary.expenseByCategory;
            return Column(
              spacing: 12,
              children: [
                CategoryDonut(
                  totals: totals,
                  total: income ? summary.income : summary.expense,
                  currency: currency,
                ),
                CategoryBreakdownList(
                  totals: totals,
                  currency: currency,
                  emptyText: income
                      ? context.l10n.noIncomeThisMonth
                      : context.l10n.noExpensesThisMonth,
                ),
              ],
            );
          },
        ),
        if (trend != null) MonthTrendChart(months: trend!, currency: currency),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(label, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
