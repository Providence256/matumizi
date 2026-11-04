import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/goals/domain/savings_goal.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// "What to do now" for a goal: reached, overdue, monthly effort, or what
/// is left.
String goalStatus(GoalProgress progress, AppLocalizations l10n, DateTime now) {
  if (progress.isReached) return l10n.goalReached;
  if (progress.isOverdue(now)) return l10n.goalOverdue;
  final currency = progress.goal.currency;
  final monthly = progress.monthlyNeeded(now);
  if (monthly != null) {
    return l10n.goalMonthly(
      MoneyFormat.format(monthly, currency),
      DateFormat.yMMMd().format(progress.goal.deadline!),
    );
  }
  return l10n.goalLeft(MoneyFormat.format(progress.remaining, currency));
}

class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.progress,
    required this.now,
    this.onTap,
  });

  final GoalProgress progress;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final goal = progress.goal;
    final muted = theme.textTheme.titleSmall!.copyWith(color: Colors.grey);

    return PressableScale(
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: goal.color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        progress.isReached ? Iconsax.medal_star : Iconsax.flag,
                        color: goal.color,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        goal.name,
                        style: theme.textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      formatPercent(progress.ratio * 100),
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: goal.color,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      MoneyFormat.format(progress.saved, goal.currency),
                      style: theme.textTheme.headlineSmall!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.budgetOfAmount(
                        MoneyFormat.format(goal.target, goal.currency),
                      ),
                      style: muted,
                    ),
                  ],
                ),
                AnimatedProgressBar(
                  value: progress.ratio,
                  minHeight: 10,
                  radius: 5,
                  color: goal.color,
                ),
                Text(
                  goalStatus(progress, l10n, now),
                  style: muted.copyWith(
                    color: progress.isReached
                        ? Colors.green.shade600
                        : progress.isOverdue(now)
                        ? Colors.red.shade600
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
