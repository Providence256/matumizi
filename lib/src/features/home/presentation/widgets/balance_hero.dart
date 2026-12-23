import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/hero_card.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/home/presentation/amounts_hidden_controller.dart';
import 'package:matumizi/src/features/overview/application/reports_service.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// The balance card: total, this month's income and spending, and the eye
/// that hides the amounts.
class BalanceHero extends ConsumerWidget {
  const BalanceHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(defaultCurrencyProvider);
    final balance = ref.watch(totalBalanceProvider);
    final month = ref.watch(currentMonthSummaryProvider).value;
    final hidden = ref.watch(amountsHiddenProvider);
    String format(double v) => MoneyFormat.format(v, currency);

    return HeroCard(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.totalBalance,
                  style: context.textStyles.heroLabel,
                ),
              ),
              IconButton(
                tooltip: hidden ? l10n.showBalance : l10n.hideBalance,
                onPressed: () =>
                    ref.read(amountsHiddenProvider.notifier).toggle(),
                color: context.palette.onAccent,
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
                      style: context.textStyles.heroAmount,
                    )
                  : AnimatedAmount(
                      key: const ValueKey('shown'),
                      value: balance,
                      format: format,
                      style: context.textStyles.heroAmount,
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.thisMonth, style: context.textStyles.heroCaption),
          const SizedBox(height: 6),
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
    final white = text.titleMedium!.copyWith(color: context.palette.onAccent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: context.palette.onAccent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 8,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: context.palette.onAccent.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: context.palette.onAccent),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Large text: smaller than asked rather than "Reven…".
                WordSafeText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge!.copyWith(
                    color: context.palette.onAccent.withValues(alpha: 0.85),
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
