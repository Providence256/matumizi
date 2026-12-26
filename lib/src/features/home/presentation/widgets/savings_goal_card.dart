import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/home/presentation/amounts_hidden_controller.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/home/presentation/widgets/goal_ring.dart';
import 'package:matumizi/src/features/home/presentation/widgets/dashboard_card.dart';

class SavingsGoalCard extends ConsumerWidget {
  const SavingsGoalCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hidden = ref.watch(amountsHiddenProvider);
    final goals = ref.watch(goalsProvider).value ?? const [];

    if (goals.isEmpty) {
      return DashboardCard(
        onTap: () => context.openDetail(AppRoute.goal.name),
        child: EmptyCardContent(
          title: l10n.glanceGoal,
          text: l10n.homeStartGoal,
          action: l10n.createAGoal,
        ),
      );
    }

    // The unreached goal closest to its target (a reached one otherwise).
    final open = goals.where((g) => !g.isReached).toList();
    final progress = (open.isNotEmpty ? open : goals).reduce(
      (a, b) => a.ratio >= b.ratio ? a : b,
    );
    final goal = progress.goal;
    return DashboardCard(
      onTap: () =>
          context.openDetail(AppRoute.goalDetails.name, extra: goal.id),
      child: Row(
        spacing: 18,
        children: [
          GoalRing(ratio: progress.ratio),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  l10n.glanceGoal,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: dashboardTitleStyle(theme),
                ),
                Text(
                  goal.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: dashboardMutedStyle(context),
                ),
                if (hidden)
                  Text(hiddenAmount, style: dashboardMutedStyle(context))
                else
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: MoneyFormat.format(
                            progress.saved,
                            goal.currency,
                          ),
                          style: theme.textTheme.titleSmall!.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' ${l10n.budgetOfAmount(MoneyFormat.format(goal.target, goal.currency))}',
                          style: dashboardMutedStyle(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
