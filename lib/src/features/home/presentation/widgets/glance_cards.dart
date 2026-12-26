import 'package:matumizi/src/routing/app_layout.dart';
import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/budget/presentation/budget_providers.dart';
import 'package:matumizi/src/features/budget/presentation/widgets/budget_card.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/debts/data/debts_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/home/presentation/amounts_hidden_controller.dart';
import 'package:matumizi/src/features/subscriptions/domain/subscription_costs.dart';
import 'package:matumizi/src/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

/// Cards sliding sideways: budgets, next charge, savings goal, money to
/// receive or pay back. Only what the user has set up; a nudge to create a
/// budget otherwise.
class GlanceCards extends ConsumerWidget {
  const GlanceCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = clock.now();
    final hidden = ref.watch(amountsHiddenProvider);
    final cards = <Widget>[];

    // Budgets: how many on track, and the one closest to its limit.
    final budgets = ref.watch(budgetProgressListProvider).value ?? const [];
    if (budgets.isNotEmpty) {
      final ok = budgets.where((b) => b.status == BudgetStatus.onTrack).length;
      final tightest = budgets.reduce((a, b) => a.ratio >= b.ratio ? a : b);
      cards.add(
        _GlanceCard(
          icon: Iconsax.chart_21,
          color: tightest.status.colorIn(context),
          title: l10n.budgetsTitle,
          value: l10n.glanceBudgetsOk(ok, budgets.length),
          detail: tightest.budget.name,
          progress: tightest.ratio,
          onTap: () => context.goNamed(AppRoute.budgets.name),
        ),
      );
    } else {
      cards.add(
        _GlanceCard(
          icon: Iconsax.add_circle,
          color: context.palette.brand,
          title: l10n.budgetsTitle,
          value: l10n.createABudget,
          detail: l10n.glanceStartBudget,
          onTap: () => context.openDetail(AppRoute.newBudget.name),
        ),
      );
    }

    // Next subscription charge.
    final subscriptions = ref.watch(subscriptionsOverviewProvider).value;
    final next = subscriptions?.running.firstOrNull;
    if (next != null) {
      final category = ref.watch(categoryByIdProvider(next.categoryId));
      final comment = next.comment?.trim() ?? '';
      final days = daysUntil(next, now);
      cards.add(
        _GlanceCard(
          icon: Iconsax.receipt_2,
          color: context.palette.charge,
          title: l10n.glanceNextCharge,
          value: hidden
              ? hiddenAmount
              : MoneyFormat.format(
                  next.amountInAccountCurr,
                  next.accountCurrency,
                ),
          detail:
              '${comment.isNotEmpty ? comment : category?.displayTitle(l10n) ?? ''}'
              ' · ${days <= 0
                  ? l10n.chargeToday
                  : days == 1
                  ? l10n.chargeTomorrow
                  : l10n.chargeInDays(days)}',
          onTap: () => context.openDetail(AppRoute.subscriptions.name),
        ),
      );
    }

    // The savings goal closest to being reached.
    final goals = [
      for (final g in ref.watch(goalsProvider).value ?? const [])
        if (!g.isReached) g,
    ];
    if (goals.isNotEmpty) {
      final goal = goals.reduce((a, b) => a.ratio >= b.ratio ? a : b);
      cards.add(
        _GlanceCard(
          icon: Iconsax.flag,
          color: goal.goal.color,
          title: l10n.glanceGoal,
          value: '${(goal.ratio * 100).round()} %',
          detail: goal.goal.name,
          progress: goal.ratio,
          onTap: () => context.openDetail(
            AppRoute.goalDetails.name,
            extra: goal.goal.id,
          ),
        ),
      );
    }

    // Money lent or borrowed, still open (first currency).
    final debts = ref.watch(debtsProvider).value ?? const [];
    for (final direction in DebtDirection.values) {
      final totals = remainingByCurrency(debts, direction);
      if (totals.isEmpty) continue;
      final code = totals.keys.first;
      final currency = debts
          .firstWhere((d) => d.debt.currency.code == code)
          .debt
          .currency;
      final lent = direction == DebtDirection.lent;
      cards.add(
        _GlanceCard(
          icon: lent ? Iconsax.money_recive : Iconsax.money_send,
          color: lent ? context.palette.success : context.palette.accent,
          title: lent ? l10n.glanceToReceive : l10n.glanceToPay,
          value: hidden
              ? hiddenAmount
              : MoneyFormat.format(totals[code]!, currency),
          detail: l10n.debtsTitle,
          onTap: () => context.openDetail(AppRoute.debts.name),
        ),
      );
    }

    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) => FadeSlideIn(index: i, child: cards[i]),
      ),
    );
  }
}

class _GlanceCard extends StatelessWidget {
  const _GlanceCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.detail,
    required this.onTap,
    this.progress,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final String detail;
  final double? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PressableScale(
      child: Material(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Container(
            width: 180,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: color.withValues(alpha: 0.18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 16, color: color),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: context.palette.textSubtle,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: theme.textTheme.titleLarge!.copyWith(color: color),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge!.copyWith(
                    fontWeight: FontWeight.normal,
                    color: context.palette.textSubtle,
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  AnimatedProgressBar(
                    value: progress!.clamp(0, 1),
                    color: color,
                    minHeight: 5,
                    radius: 3,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
