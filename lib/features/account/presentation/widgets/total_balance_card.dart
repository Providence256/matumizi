import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/hero_card.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/home/data/amounts_visibility.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// Accounts screen header: the total of every account, and how many.
class TotalBalanceCard extends ConsumerWidget {
  const TotalBalanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final currency = ref.watch(defaultCurrencyProvider);
    final total = ref.watch(totalBalanceProvider);
    final count = ref.watch(accountsProvider).length;
    // Same "hide amounts" as the Home card.
    final hidden = ref.watch(amountsHiddenProvider);

    return HeroCard(
      colors: HeroColors.accounts,
      icon: Iconsax.bank,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(context.l10n.totalBalance, style: text.heroLabel),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: hidden
                ? Text(hiddenAmount, style: text.heroAmount)
                : AnimatedAmount(
                    value: total,
                    format: (v) => MoneyFormat.format(v, currency),
                    style: text.heroAmount,
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.l10n.accountsCount(count),
              style: text.heroCaption,
            ),
          ),
        ],
      ),
    );
  }
}
