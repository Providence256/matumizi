import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/debts/presentation/widgets/debt_card.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// Who, how much is left, by when: on a wash of the debt's colour.
class DebtSummaryCard extends StatelessWidget {
  const DebtSummaryCard({
    super.key,
    required this.progress,
    required this.color,
  });

  final DebtProgress progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final debt = progress.debt;
    final now = clock.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            context.palette.tint(color, Tint.gradient),
            context.palette.tint(color, Tint.faint),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Center(
            child: Container(
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                initialsOf(debt.person),
                style: theme.textTheme.headlineSmall!.copyWith(
                  color: context.palette.onAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            debt.direction == DebtDirection.lent
                ? l10n.debtOwesYou(debt.person)
                : l10n.debtYouOwe(debt.person),
            textAlign: TextAlign.center,
            style: context.textStyles.itemTitle,
          ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                MoneyFormat.format(progress.remaining, debt.currency),
                style: theme.textTheme.headlineMedium!.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Text(
            l10n.debtRemainingOf(
              MoneyFormat.format(progress.remaining, debt.currency),
              MoneyFormat.format(debt.amount, debt.currency),
            ),
            textAlign: TextAlign.center,
            style: context.textStyles.itemMuted,
          ),
          const SizedBox(height: 6),
          ItemProgressBar(value: progress.ratio, color: color),
          const SizedBox(height: 4),
          Center(
            child: ItemPill(
              text: debtStatus(progress, l10n, now),
              color: progress.isOverdue(now) ? context.palette.expense : color,
            ),
          ),
          if (debt.note != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                Icon(
                  Iconsax.note_1,
                  size: 14,
                  color: context.textStyles.itemMuted.color,
                ),
                Flexible(
                  child: Text(
                    debt.note!,
                    textAlign: TextAlign.center,
                    style: context.textStyles.itemMuted,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
