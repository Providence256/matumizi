import 'package:matumizi/src/common_widgets/ui_id.dart';
import 'package:matumizi/src/constants/ui_ids.dart';
import 'package:matumizi/src/routing/app_layout.dart';
import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/empty_screen_widget.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/budget/presentation/budget_providers.dart';
import 'package:matumizi/src/features/budget/presentation/widgets/budget_card.dart';
import 'package:matumizi/src/features/goals/presentation/goals_tab.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// The Wallet tab: budgets and savings goals.
class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen>
    with SingleTickerProviderStateMixin {
  late final _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.walletTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            // The add button creates a budget or a goal, depending on the tab.
            child: ListenableBuilder(
              listenable: _tabController,
              builder: (context, _) {
                final goals = _tabController.index == 1;
                return IconButton(
                  tooltip: goals ? l10n.newGoal : l10n.newBudget,
                  onPressed: () => context.openDetail(
                    goals ? AppRoute.goal.name : AppRoute.newBudget.name,
                  ),
                  icon: const Icon(Iconsax.add_square),
                );
              },
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.budgetsTitle),
            UiId(UiIds.goalsTab, child: Tab(text: l10n.goalsTab)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_BudgetsTab(), GoalsTab()],
      ),
    );
  }
}

class _BudgetsTab extends ConsumerWidget {
  const _BudgetsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(budgetProgressListProvider);
    final now = clock.now();

    return progressAsync.when(
      data: (progressList) {
        if (progressList.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 20,
              children: [
                EmptyScreenWidget(
                  title: context.l10n.noBudgetsYet,
                  subTitle: context.l10n.noBudgetsSubtitle,
                  icon: Iconsax.wallet_money,
                ),
                FilledButton.icon(
                  onPressed: () => context.openDetail(AppRoute.newBudget.name),
                  icon: const Icon(Iconsax.add),
                  label: Text(context.l10n.createABudget),
                ),
              ],
            ),
          );
        }

        return ListView(
          // Bottom padding keeps the last card above the centre FAB.
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            _StatusSummary(progressList: progressList),
            const SizedBox(height: 16),
            for (final (i, progress) in progressList.indexed)
              FadeSlideIn(
                index: i,
                child: BudgetCard(
                  progress: progress,
                  now: now,
                  onTap: () => context.openDetail(
                    AppRoute.newBudget.name,
                    extra: progress.budget,
                  ),
                ),
              ),
          ],
        );
      },
      error: (e, st) => Center(child: Text(errorMessage(e, context.l10n))),
      loading: () => SkeletonList.cards(height: 150),
    );
  }
}

/// "3 on track · 1 near limit · 1 over budget".
class _StatusSummary extends StatelessWidget {
  const _StatusSummary({required this.progressList});

  final List<BudgetProgress> progressList;

  @override
  Widget build(BuildContext context) {
    int count(BudgetStatus status) =>
        progressList.where((p) => p.status == status).length;

    final l10n = context.l10n;
    final entries = [
      (BudgetStatus.onTrack, l10n.countOnTrack),
      (BudgetStatus.warning, l10n.countNearLimit),
      (BudgetStatus.exceeded, l10n.countOverBudget),
    ].where((e) => count(e.$1) > 0);

    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        for (final (status, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: status.colorIn(context),
                  shape: BoxShape.circle,
                ),
              ),
              Text(
                label(count(status)),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
      ],
    );
  }
}
