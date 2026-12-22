import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/hero_card.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/home/presentation/amounts_hidden_controller.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Accounts screen header: the total of every account, and how many.
class TotalBalanceCard extends ConsumerWidget {
  const TotalBalanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(defaultCurrencyProvider);
    final total = ref.watch(totalBalanceProvider);
    final count = ref.watch(accountsProvider).length;
    // Same "hide amounts" as the Home card.
    final hidden = ref.watch(amountsHiddenProvider);

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(context.l10n.totalBalance, style: context.textStyles.heroLabel),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: hidden
                ? Text(hiddenAmount, style: context.textStyles.heroAmount)
                : AnimatedAmount(
                    value: total,
                    format: (v) => MoneyFormat.format(v, currency),
                    style: context.textStyles.heroAmount,
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: context.palette.onAccent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.l10n.accountsCount(count),
              style: context.textStyles.heroCaption,
            ),
          ),
        ],
      ),
    );
  }
}
