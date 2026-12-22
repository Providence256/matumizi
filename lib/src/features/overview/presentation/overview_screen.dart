import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/overview/application/reports_service.dart';
import 'package:matumizi/src/features/overview/presentation/overview_providers.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/period_selector.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/overview_content.dart';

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
    final lastMonth = ref.watch(selectedMonthProvider);
    final period = ref.watch(overviewPeriodProvider);
    final style = ref.watch(chartStyleProvider);
    final reportAsync = ref.watch(
      periodReportProvider((lastMonth: lastMonth, months: period.months)),
    );
    final currency = ref.watch(defaultCurrencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.overviewTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 20,
          children: [
            PeriodSelector(lastMonth: lastMonth, period: period),
            reportAsync.when(
              data: (report) => OverviewContent(
                report: report,
                style: style,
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
