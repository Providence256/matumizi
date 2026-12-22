import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
    final l10n = context.l10n;
    final goal = progress.goal;
    final color = goal.color.readable(context);
    final statusColor = progress.isReached
        ? context.palette.income
        : progress.isOverdue(now)
        ? context.palette.expense
        : null;

    return ItemCard(
      onTap: onTap,
      color: color,
      badge: Icon(progress.isReached ? Iconsax.medal_star : Iconsax.flag),
      title: goal.name,
      subtitle: goalStatus(progress, l10n, now),
      subtitleColor: statusColor,
      trailing: ItemPill(
        text: formatPercent(progress.ratio * 100),
        color: color,
      ),
      children: [
        ItemAmount(
          amount: MoneyFormat.format(progress.saved, goal.currency),
          of: l10n.budgetOfAmount(
            MoneyFormat.format(goal.target, goal.currency),
          ),
        ),
        ItemProgressBar(value: progress.ratio, color: color),
      ],
    );
  }
}
