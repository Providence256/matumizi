import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

/// A repayment in the history: swipe it away to delete it.
class DebtPaymentRow extends StatelessWidget {
  const DebtPaymentRow({
    super.key,
    required this.payment,
    required this.currency,
    required this.color,
    required this.onDelete,
  });

  final DebtPayment payment;
  final Currency currency;
  final Color color;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateFormat = DateFormat.yMMMd();
    return Dismissible(
      key: ValueKey(payment.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: context.palette.dismiss,
        child: Icon(Iconsax.trash, color: context.palette.onAccent),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.palette.tint(color, Tint.soft),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(Iconsax.money_recive, size: 18, color: color),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    (payment.note?.trim().isNotEmpty ?? false)
                        ? payment.note!.trim()
                        : l10n.repaymentLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.itemTitleSmall,
                  ),
                  Text(
                    dateFormat.format(payment.date),
                    style: context.textStyles.itemMuted,
                  ),
                ],
              ),
            ),
            Text(
              MoneyFormat.format(payment.amount, currency),
              style: context.textStyles.itemAmountSmall,
            ),
          ],
        ),
      ),
    );
  }
}
