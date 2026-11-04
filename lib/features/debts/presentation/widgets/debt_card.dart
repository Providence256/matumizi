import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Green for money coming back, red for money to pay back.
Color debtColor(DebtDirection direction) =>
    direction == DebtDirection.lent ? Colors.green : Colors.red;

/// "Overdue since …", "Due …", or when the money changed hands.
String debtStatus(DebtProgress progress, AppLocalizations l10n, DateTime now) {
  final debt = progress.debt;
  if (progress.isSettled) return l10n.debtSettled;
  final due = debt.dueDate;
  if (due != null) {
    final date = DateFormat.yMMMd().format(due);
    return progress.isOverdue(now)
        ? l10n.debtOverdueSince(date)
        : l10n.debtDueOn(date);
  }
  final date = DateFormat.yMMMd().format(debt.date);
  return debt.direction == DebtDirection.lent
      ? l10n.debtLentOn(date)
      : l10n.debtBorrowedOn(date);
}

/// First letters of the first two words: "Marie Dupont" -> "MD".
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.take(2).map((w) => w.characters.first.toUpperCase()).join();
}

class DebtCard extends StatelessWidget {
  const DebtCard({
    super.key,
    required this.progress,
    required this.now,
    this.onTap,
  });

  final DebtProgress progress;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final debt = progress.debt;
    final color = progress.isSettled ? Colors.grey : debtColor(debt.direction);
    final overdue = progress.isOverdue(now);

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
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: color.withValues(alpha: 0.15),
                      child: Text(
                        initialsOf(debt.person),
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                    // 3/5 for the name and status, at most 2/5 for the amount.
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            debt.person,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge,
                          ),
                          Text(
                            debtStatus(progress, l10n, now),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall!.copyWith(
                              color: overdue ? Colors.red : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // The amount shrinks rather than squeezing the name.
                    Expanded(
                      flex: 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          MoneyFormat.format(
                            progress.isSettled
                                ? debt.amount
                                : progress.remaining,
                            debt.currency,
                          ),
                          style: theme.textTheme.titleLarge!.copyWith(
                            color: color,
                            decoration: progress.isSettled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!progress.isSettled && progress.paid > 0)
                  AnimatedProgressBar(
                    value: progress.ratio,
                    minHeight: 6,
                    color: color,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
