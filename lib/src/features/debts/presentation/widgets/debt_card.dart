import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:intl/intl.dart';

/// Green for money coming back, red for money to pay back.
Color debtColor(BuildContext context, DebtDirection direction) =>
    direction == DebtDirection.lent
    ? context.palette.income
    : context.palette.expense;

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
    final l10n = context.l10n;
    final debt = progress.debt;
    final color = progress.isSettled
        ? context.palette.neutral
        : debtColor(context, debt.direction);
    final overdue = progress.isOverdue(now);

    return ItemCard(
      onTap: onTap,
      color: color,
      badge: Text(initialsOf(debt.person)),
      title: debt.person,
      subtitle: debtStatus(progress, l10n, now),
      subtitleColor: overdue ? context.palette.expense : null,
      highlighted: overdue,
      // The amount shrinks rather than squeezing the name.
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.35,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            MoneyFormat.format(
              progress.isSettled ? debt.amount : progress.remaining,
              debt.currency,
            ),
            style: context.textStyles.itemAmountLarge
                .copyWith(color: color)
                .copyWith(
                  decoration: progress.isSettled
                      ? TextDecoration.lineThrough
                      : null,
                ),
          ),
        ),
      ),
      children: [
        if (!progress.isSettled && progress.paid > 0)
          ItemProgressBar(value: progress.ratio, color: color),
      ],
    );
  }
}
