import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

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
          color: context.palette.accent,
          onTap: () => context.pushNamed(
            AppRoute.transaction.name,
            extra: TransactionType.expense,
          ),
        ),
        _QuickAction(
          icon: Iconsax.arrow_down,
          label: l10n.incomeLabel,
          color: context.palette.success,
          onTap: () => context.pushNamed(
            AppRoute.transaction.name,
            extra: TransactionType.income,
          ),
        ),
        _QuickAction(
          icon: Iconsax.arrow_swap_horizontal,
          label: l10n.quickTransfer,
          color: context.palette.transfer,
          onTap: () => context.openDetail(AppRoute.newTransfer.name),
        ),
        _QuickAction(
          icon: Iconsax.chart_21,
          label: l10n.budgetsTitle,
          color: context.palette.brand,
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
          // Sides too: the labels never touch, even shrunk to fit.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
            child: Column(
              spacing: 6,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color),
                ),
                // Large text: smaller than asked rather than "Dépe…".
                WordSafeText(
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
