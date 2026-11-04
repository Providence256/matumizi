import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/hero_card.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/authentication/data/auth_repository.dart';
import 'package:expense_tracker/features/budget/domain/budget_progress.dart';
import 'package:expense_tracker/features/budget/presentation/budget_providers.dart';
import 'package:expense_tracker/features/budget/presentation/widgets/budget_card.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/debts/data/debts_repository.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/goals/data/goals_repository.dart';
import 'package:expense_tracker/features/home/data/amounts_visibility.dart';
import 'package:expense_tracker/features/overview/presentation/overview_providers.dart';
import 'package:expense_tracker/features/profile/data/profile_photo.dart';
import 'package:expense_tracker/features/profile/presentation/widgets/user_avatar.dart';
import 'package:expense_tracker/features/subscriptions/domain/subscription_costs.dart';
import 'package:expense_tracker/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// "Bonjour, Jean", today's date, the user's photo (to the profile) and the
/// reminders bell.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user =
        ref.watch(currentUserProvider).value ??
        ref.read(authRepositoryProvider).currentUser;
    final firstName = user?.name.trim().split(RegExp(r'\s+')).first ?? '';
    final today = DateFormat.MMMMEEEEd().format(DateTime.now());
    String? photo;
    if (user != null) {
      ref.watch(profilePhotoProvider(user.uid));
      photo = ref.read(profilePhotoProvider(user.uid).notifier).absolutePath;
    }

    return Row(
      spacing: 12,
      children: [
        if (user != null)
          Semantics(
            button: true,
            label: l10n.profileTitle,
            child: GestureDetector(
              onTap: () => context.go('/profile'),
              child: UserAvatar(user: user, localPhotoPath: photo, size: 48),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstName.isEmpty ? l10n.hello : l10n.helloName(firstName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
              Text(
                // "jeudi 23 octobre" -> "Jeudi 23 octobre".
                today.isEmpty
                    ? today
                    : today[0].toUpperCase() + today.substring(1),
                style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: l10n.remindersTitle,
          onPressed: () => context.pushNamed(AppRoute.reminders.name),
          icon: const Icon(Iconsax.notification),
        ),
      ],
    );
  }
}

/// The balance card: total, this month's income and spending, and the eye
/// that hides the amounts.
class BalanceHero extends ConsumerWidget {
  const BalanceHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final currency = ref.watch(defaultCurrencyProvider);
    final balance = ref.watch(totalBalanceProvider);
    final month = ref.watch(currentMonthSummaryProvider).value;
    final hidden = ref.watch(amountsHiddenProvider);
    String format(double v) => MoneyFormat.format(v, currency);

    return HeroCard(
      icon: Iconsax.wallet_3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.totalBalance, style: text.heroLabel)),
              IconButton(
                tooltip: hidden ? l10n.showBalance : l10n.hideBalance,
                onPressed: () =>
                    ref.read(amountsHiddenProvider.notifier).toggle(),
                color: Colors.white,
                visualDensity: VisualDensity.compact,
                icon: Icon(hidden ? Iconsax.eye_slash : Iconsax.eye),
              ),
            ],
          ),
          // Counts up to the balance; shrinks rather than overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: hidden
                  ? Text(
                      hiddenAmount,
                      key: const ValueKey('hidden'),
                      style: text.heroAmount,
                    )
                  : AnimatedAmount(
                      key: const ValueKey('shown'),
                      value: balance,
                      format: format,
                      style: text.heroAmount,
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(l10n.thisMonth, style: text.heroCaption),
          const SizedBox(height: 8),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _MonthPill(
                  icon: Iconsax.arrow_down,
                  label: l10n.incomes,
                  value: month?.income,
                  format: format,
                  hidden: hidden,
                ),
              ),
              Expanded(
                child: _MonthPill(
                  icon: Iconsax.arrow_up_3,
                  label: l10n.expenses,
                  value: month?.expense,
                  format: format,
                  hidden: hidden,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Frosted pill for this month's income or spending, on the balance card.
class _MonthPill extends StatelessWidget {
  const _MonthPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.format,
    required this.hidden,
  });

  final IconData icon;
  final String label;
  final double? value;
  final String Function(double) format;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final white = text.titleMedium!.copyWith(color: Colors.white);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 8,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: Colors.white),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge!.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: hidden || value == null
                      ? Text(hidden ? hiddenAmount : '…', style: white)
                      : AnimatedAmount(
                          value: value!,
                          format: format,
                          style: white,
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

/// Expense, income, transfer, budgets: one tap from Home.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _QuickAction(
          icon: Iconsax.arrow_up_3,
          label: l10n.expenseLabel,
          color: const Color(0xFFFF6B39),
          onTap: () => context.pushNamed(
            AppRoute.transaction.name,
            extra: TransactionType.expense,
          ),
        ),
        _QuickAction(
          icon: Iconsax.arrow_down,
          label: l10n.incomeLabel,
          color: const Color(0xFF1FA463),
          onTap: () => context.pushNamed(
            AppRoute.transaction.name,
            extra: TransactionType.income,
          ),
        ),
        _QuickAction(
          icon: Iconsax.arrow_swap_horizontal,
          label: l10n.quickTransfer,
          color: const Color(0xFF3D7BF5),
          onTap: () => context.pushNamed(AppRoute.newTransfer.name),
        ),
        _QuickAction(
          icon: Iconsax.chart_21,
          label: l10n.budgetsTitle,
          color: const Color(0xFF8635F2),
          onTap: () => context.goNamed(AppRoute.budgets.name),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              spacing: 8,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: color),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cards sliding sideways: budgets, next charge, savings goal, money to
/// receive or pay back. Only what the user has set up; a nudge to create a
/// budget otherwise.
class GlanceCards extends ConsumerWidget {
  const GlanceCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = DateTime.now();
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
          color: tightest.status.color,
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
          color: const Color(0xFF8635F2),
          title: l10n.budgetsTitle,
          value: l10n.createABudget,
          detail: l10n.glanceStartBudget,
          onTap: () => context.pushNamed(AppRoute.newBudget.name),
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
          color: const Color(0xFFE5427A),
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
          onTap: () => context.pushNamed(AppRoute.subscriptions.name),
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
          onTap: () =>
              context.pushNamed(AppRoute.goalDetails.name, extra: goal.goal.id),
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
          color: lent ? const Color(0xFF1FA463) : const Color(0xFFFF6B39),
          title: lent ? l10n.glanceToReceive : l10n.glanceToPay,
          value: hidden
              ? hiddenAmount
              : MoneyFormat.format(totals[code]!, currency),
          detail: l10n.debtsTitle,
          onTap: () => context.pushNamed(AppRoute.debts.name),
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
                          color: Colors.grey.shade600,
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
                    color: Colors.grey.shade600,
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
