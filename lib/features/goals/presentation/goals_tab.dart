import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/empty_screen_widget.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/features/goals/data/goals_repository.dart';
import 'package:expense_tracker/features/goals/presentation/widgets/goal_card.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

/// The savings goals, in the Wallet tab next to the budgets.
class GoalsTab extends ConsumerWidget {
  const GoalsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = DateTime.now();

    return ref
        .watch(goalsProvider)
        .when(
          data: (goals) {
            if (goals.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 20,
                  children: [
                    EmptyScreenWidget(
                      title: l10n.noGoalsYet,
                      subTitle: l10n.noGoalsSubtitle,
                      icon: Iconsax.flag,
                    ),
                    FilledButton.icon(
                      onPressed: () => context.pushNamed(AppRoute.goal.name),
                      icon: const Icon(Iconsax.add),
                      label: Text(l10n.createAGoal),
                    ),
                  ],
                ),
              );
            }
            return ListView.separated(
              // Bottom padding keeps the last card above the centre FAB.
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              itemCount: goals.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => FadeSlideIn(
                index: index,
                child: GoalCard(
                  progress: goals[index],
                  now: now,
                  onTap: () => context.pushNamed(
                    AppRoute.goalDetails.name,
                    extra: goals[index].goal.id,
                  ),
                ),
              ),
            );
          },
          error: (e, _) => Center(child: Text(errorMessage(e, l10n))),
          loading: () => SkeletonList.cards(height: 120),
        );
  }
}
