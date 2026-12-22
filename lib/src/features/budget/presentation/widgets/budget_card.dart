import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';

extension BudgetStatusColor on BudgetStatus {
  Color colorIn(BuildContext context) => switch (this) {
    BudgetStatus.onTrack => context.palette.income,
    BudgetStatus.warning => context.palette.warning,
    BudgetStatus.exceeded => context.palette.expense,
  };
}

class BudgetCard extends ConsumerWidget {
  const BudgetCard({
    super.key,
    required this.progress,
    required this.now,
    this.onTap,
  });

  final BudgetProgress progress;
  final DateTime now;
  final VoidCallback? onTap;

  static const _maxNames = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final budget = progress.budget;
    final statusColor = progress.status.colorIn(context);
    final categories = [
      for (final id in budget.categoryIds) ref.watch(categoryByIdProvider(id)),
    ].nonNulls.toList();
    final single = categories.length == 1 ? categories.single : null;
    final badgeColor =
        single?.iconColor.readable(context) ?? theme.colorScheme.primary;

    // "Toutes les dépenses", or "Courses, Café +2".
    final names = [
      for (final c in categories.take(_maxNames)) c.displayTitle(l10n),
    ].join(', ');
    final scope = categories.isEmpty
        ? l10n.allExpenses
        : categories.length > _maxNames
        ? '$names +${categories.length - _maxNames}'
        : names;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ItemCard(
        onTap: onTap,
        color: badgeColor,
        badge: single == null
            ? Icon(categories.isEmpty ? Iconsax.wallet_3 : Iconsax.category)
            : SvgPicture.asset(
                single.iconName,
                height: 22,
                colorFilter: ColorFilter.mode(badgeColor, BlendMode.srcIn),
              ),
        title: budget.name,
        subtitle: scope,
        trailing: ItemPill(
          text: budget.period.currentLabel(l10n),
          color: theme.colorScheme.primary,
        ),
        children: [
          ItemAmount(
            amount: MoneyFormat.format(progress.spent, budget.currency),
            of: l10n.budgetOfAmount(
              MoneyFormat.format(budget.amount, budget.currency),
            ),
            color: statusColor,
          ),
          ItemProgressBar(
            value: progress.ratio,
            color: statusColor,
            marker: progress.elapsedFraction(now),
          ),
          Text(
            _footer(l10n),
            style: context.textStyles.itemMuted.copyWith(
              color: _footerColor(context),
              fontWeight: progress.status == BudgetStatus.onTrack
                  ? null
                  : FontWeight.w600,
            ),
          ),
          if (progress.unconvertedCount > 0)
            Row(
              spacing: 6,
              children: [
                Icon(
                  Iconsax.warning_2,
                  size: 14,
                  color: context.palette.caution,
                ),
                Expanded(
                  child: Text(
                    l10n.budgetExpensesNotCounted(progress.unconvertedCount),
                    style: context.textStyles.itemMuted.copyWith(
                      color: context.palette.caution,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  String _footer(AppLocalizations l10n) {
    final currency = progress.budget.currency;
    if (progress.status == BudgetStatus.exceeded) {
      return l10n.budgetOverBy(
        MoneyFormat.format(-progress.remaining, currency),
      );
    }

    final left = MoneyFormat.format(progress.remaining, currency);
    final days = progress.daysLeft(now);
    if (days <= 1) return l10n.budgetLeftToday(left);
    return l10n.budgetLeftPerDay(
      left,
      MoneyFormat.format(progress.dailyAllowance(now), currency),
      days,
    );
  }

  Color? _footerColor(BuildContext context) =>
      progress.status == BudgetStatus.onTrack
      ? null
      : progress.status.colorIn(context);
}
