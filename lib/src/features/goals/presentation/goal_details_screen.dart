import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/features/goals/presentation/goal_controller.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/common_widgets/menu_group.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/goals/presentation/widgets/goal_summary_card.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/goals/presentation/widgets/goal_move_row.dart';
import 'package:matumizi/src/features/goals/presentation/widgets/goal_amount_sheet.dart';

/// One goal: where it stands, add or withdraw money, and the history.
class GoalDetailsScreen extends ConsumerWidget {
  const GoalDetailsScreen({super.key, required this.goalId});

  final String goalId;

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    GoalProgress progress, {
    required bool withdraw,
  }) async {
    final result = await showModalBottomSheet<({double amount, String note})>(
      context: context,
      // In front of the bottom navigation bar, not inside the tab.
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => GoalAmountSheet(progress: progress, withdraw: withdraw),
    );
    if (result == null) return;
    await ref
        .read(goalControllerProvider.notifier)
        .addContribution(
          goalId: goalId,
          amount: withdraw ? -result.amount : result.amount,
          note: result.note,
        );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: l10n.deleteGoal,
        subTitle: l10n.deleteGoalMessage(goal.name),
        icon: Iconsax.trash,
        actionTitle: l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;
    final deleted = await ref
        .read(goalControllerProvider.notifier)
        .deleteGoal(goal.id);
    if (deleted && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    ref.listen(
      goalControllerProvider,
      (_, next) => next.showToastOnError(context),
    );
    final progress = ref.watch(goalProvider(goalId));

    // Deleted (here or on another phone) or still loading.
    if (progress == null) {
      return Scaffold(appBar: AppBar(), body: const SkeletonDetails());
    }

    final goal = progress.goal;
    final color = goal.color.readable(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name, style: theme.textTheme.headlineSmall),
        actions: [
          IconButton(
            tooltip: l10n.editGoal,
            onPressed: () => context.pushNamed(AppRoute.goal.name, extra: goal),
            icon: const Icon(Iconsax.edit_2),
          ),
          IconButton(
            tooltip: l10n.deleteGoal,
            onPressed: () => _delete(context, ref, goal),
            icon: Icon(Iconsax.trash, color: context.palette.danger),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          FadeSlideIn(
            child: GoalSummaryCard(progress: progress, color: color),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            index: 1,
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () =>
                        _move(context, ref, progress, withdraw: false),
                    icon: const Icon(Iconsax.add),
                    label: Text(l10n.addMoney),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: progress.saved > 0
                        ? () => _move(context, ref, progress, withdraw: true)
                        : null,
                    icon: const Icon(Iconsax.minus),
                    label: Text(l10n.withdraw),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (progress.contributions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.noContributions,
                textAlign: TextAlign.center,
                style: context.textStyles.itemMutedLarge,
              ),
            )
          else
            FadeSlideIn(
              index: 2,
              child: MenuGroup(
                title: l10n.history,
                children: [
                  for (final c in progress.contributions)
                    Dismissible(
                      key: ValueKey(c.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => ref
                          .read(goalControllerProvider.notifier)
                          .deleteContribution(c.id),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        color: context.palette.dismiss,
                        child: Icon(
                          Iconsax.trash,
                          color: context.palette.onAccent,
                        ),
                      ),
                      child: GoalMoveRow(
                        deposit: c.amount >= 0,
                        // The note, else what it was.
                        title: (c.note?.trim().isNotEmpty ?? false)
                            ? c.note!.trim()
                            : c.amount >= 0
                            ? l10n.goalDeposit
                            : l10n.goalWithdrawal,
                        date: DateFormat.yMMMd().format(c.date),
                        amount:
                            '${c.amount >= 0 ? '+' : '-'} ${MoneyFormat.format(c.amount.abs(), goal.currency)}',
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
