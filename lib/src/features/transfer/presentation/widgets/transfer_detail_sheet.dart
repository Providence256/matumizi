import 'package:matumizi/src/utils/time_of_day_x.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_save_notifier.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/transfer/presentation/widgets/transfer_row.dart';

// ── Detail Bottom Sheet ───────────────────────────────────────────────────────

class TransferDetailSheet extends ConsumerWidget {
  const TransferDetailSheet({super.key, required this.transfer});
  final Transfer transfer;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: context.l10n.deleteTransfer,
        subTitle: context.l10n.deleteTransferMessage,
        icon: Iconsax.trash,
        actionTitle: context.l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;

    await ref.read(transferSaveProvider.notifier).deleteTransfer(transfer);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.palette.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Icon
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: context.palette.tint(context.palette.transfer, Tint.badge),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Iconsax.arrow_swap_horizontal,
              color: context.palette.transfer,
              size: 24,
            ),
          ),
          const SizedBox(height: 14),

          // Amount
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                MoneyFormat.format(transfer.amountFrom, transfer.fromCurrency),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              DateFormat.MMMMEEEEd().format(transfer.date),
              if (transfer.date.hasTimeOfDay)
                DateFormat.Hm().format(transfer.date),
            ].join(' · '),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
          ),

          const SizedBox(height: 24),

          // Detail rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Divider(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  height: 1,
                ),
                _DetailRow(
                  label: context.l10n.from,
                  value: transferAccountName(
                    ref,
                    context.l10n,
                    transfer.fromAccountId,
                  ),
                ),
                _DetailRow(
                  label: context.l10n.to,
                  value: transferAccountName(
                    ref,
                    context.l10n,
                    transfer.toAccountId,
                  ),
                ),
                _DetailRow(
                  label: context.l10n.received,
                  value: MoneyFormat.format(
                    transfer.amountTo,
                    transfer.toCurrency,
                  ),
                ),

                if (transfer.comment != null)
                  _DetailRow(
                    label: context.l10n.note,
                    value: transfer.comment!,
                  ),
                Divider(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  height: 1,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.pop();
                      context.pushNamed(
                        AppRoute.newTransfer.name,
                        extra: transfer,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Iconsax.edit, size: 16),
                    label: Text(context.l10n.edit),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmDelete(context, ref),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(color: theme.colorScheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Iconsax.trash, size: 16),
                    label: Text(context.l10n.delete),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      // The label keeps its width; the value takes the rest, right-aligned,
      // and ends with "…" instead of running off the edge.
      child: Row(
        spacing: 16,
        children: [
          Text(label, style: context.textStyles.itemMutedLarge),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
