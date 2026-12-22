import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/home/presentation/amounts_hidden_controller.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the money is spread: a bar in the accounts' colours, then each
/// account with its share. Tap one to edit it.
class AccountsBreakdown extends ConsumerWidget {
  const AccountsBreakdown({
    super.key,
    required this.accounts,
    required this.onTap,
  });

  final List<Account> accounts;
  final ValueChanged<Account> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shares = ref.watch(accountSharesProvider);
    final hidden = ref.watch(amountsHiddenProvider);
    final sorted = [...accounts]
      ..sort((a, b) => (shares[b.id] ?? 0).compareTo(shares[a.id] ?? 0));
    final inBar = [
      for (final a in sorted)
        if ((shares[a.id] ?? 0) > 0) a,
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            context.l10n.accountsBreakdown,
            style: context.textStyles.itemTitle,
          ),
          if (inBar.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                child: Row(
                  spacing: 3,
                  children: [
                    for (final a in inBar)
                      Expanded(
                        flex: ((shares[a.id] ?? 0) * 1000).round().clamp(
                          1,
                          1000,
                        ),
                        child: GrowIn(
                          // Each part grows from the left when shown.
                          builder: (context, grown) =>
                              AnimatedFractionallySizedBox(
                                duration: const Duration(milliseconds: 700),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.centerLeft,
                                widthFactor: grown ? 1 : 0,
                                heightFactor: 1,
                                child: ColoredBox(
                                  color: a.iconColor.readable(context),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          for (final a in sorted)
            InkWell(
              onTap: () => onTap(a),
              borderRadius: BorderRadius.circular(10),
              child: Row(
                spacing: 10,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: a.iconColor.readable(context),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      a.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.rowLabel,
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.35,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hidden
                            ? hiddenAmount
                            : MoneyFormat.format(a.balance, a.currency),
                        style: context.textStyles.itemMuted,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${((shares[a.id] ?? 0) * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: context.textStyles.rowValue,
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
