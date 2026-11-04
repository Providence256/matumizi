import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/budget/domain/budget_progress.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/l10n/enum_labels.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';

extension BudgetStatusColor on BudgetStatus {
  Color get color => switch (this) {
    BudgetStatus.onTrack => Colors.green.shade600,
    BudgetStatus.warning => Colors.orange.shade700,
    BudgetStatus.exceeded => Colors.red.shade600,
  };
}

class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.progress,
    required this.now,
    this.onTap,
  });

  final BudgetProgress progress;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budget = progress.budget;
    final statusColor = progress.status.color;
    final muted = theme.textTheme.titleSmall!.copyWith(color: Colors.grey);

    return PressableScale(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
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
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      budget.name,
                      style: theme.textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _Pill(text: budget.period.currentLabel(context.l10n)),
                ],
              ),
              _BudgetScope(categoryIds: budget.categoryIds),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 6,
                children: [
                  Text(
                    MoneyFormat.format(progress.spent, budget.currency),
                    style: theme.textTheme.headlineSmall!.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    context.l10n.budgetOfAmount(
                      MoneyFormat.format(budget.amount, budget.currency),
                    ),
                    style: muted,
                  ),
                ],
              ),
              _ProgressBar(
                ratio: progress.ratio,
                color: statusColor,
                pace: progress.elapsedFraction(now),
              ),
              Text(
                _footer(context.l10n),
                style: muted.copyWith(color: _footerColor()),
              ),
              if (progress.unconvertedCount > 0)
                Row(
                  spacing: 6,
                  children: [
                    Icon(Iconsax.warning_2, size: 14, color: Colors.orange),
                    Expanded(
                      child: Text(
                        context.l10n.budgetExpensesNotCounted(
                          progress.unconvertedCount,
                        ),
                        style: muted.copyWith(color: Colors.orange),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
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

  Color? _footerColor() =>
      progress.status == BudgetStatus.onTrack ? null : progress.status.color;
}

/// Spending bar with a tick at [pace]: where spending would be if spread
/// evenly over the period. Being right of the tick means spending too fast.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.ratio,
    required this.color,
    required this.pace,
  });

  final double ratio;
  final Color color;
  final double pace;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: 14,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              AnimatedProgressBar(
                value: ratio.clamp(0.0, 1.0),
                minHeight: 10,
                radius: 5,
                color: color,
              ),
              Positioned(
                left: (width * pace - 1).clamp(0.0, width - 2),
                child: Container(
                  width: 2,
                  height: 14,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "All expenses", or the icons of the tracked categories.
class _BudgetScope extends ConsumerWidget {
  const _BudgetScope({required this.categoryIds});

  final List<String> categoryIds;

  static const _maxIcons = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = Theme.of(
      context,
    ).textTheme.titleSmall!.copyWith(color: Colors.grey);

    if (categoryIds.isEmpty) {
      return Text(context.l10n.allExpenses, style: style);
    }

    final categories = [
      for (final id in categoryIds) ref.watch(categoryByIdProvider(id)),
    ].nonNulls.toList();

    return Row(
      spacing: 4,
      children: [
        for (final category in categories.take(_maxIcons))
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: category.iconColor
                  .readable(context)
                  .withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              category.iconName,
              height: 14,
              colorFilter: ColorFilter.mode(
                category.iconColor.readable(context),
                BlendMode.srcIn,
              ),
            ),
          ),
        if (categories.length > _maxIcons)
          Text('+${categories.length - _maxIcons}', style: style),
        if (categories.length == 1)
          Text(categories.single.displayTitle(context.l10n), style: style),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelMedium!.copyWith(color: primary),
      ),
    );
  }
}
