import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/features/transfer/presentation/transfer_save_notifier.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class HistorySummaryCard extends StatelessWidget {
  const HistorySummaryCard({
    super.key,
    required this.label,
    required this.transfers,
  });
  final String label;
  final List<Transfer> transfers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 16),
          child: Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              letterSpacing: 1.2,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...transfers.map((t) => _TransferCard(transfer: t)),
      ],
    );
  }
}

// ── Transfer Card ─────────────────────────────────────────────────────────────

class _TransferCard extends ConsumerWidget {
  const _TransferCard({required this.transfer});
  final Transfer transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isSameCurrency =
        transfer.fromCurrency.code == transfer.toCurrency.code;

    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: accounts + time
              Row(
                children: [
                  _AccountPill(
                    name: _accountName(
                      ref,
                      context.l10n,
                      transfer.fromAccountId,
                    ),
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Iconsax.arrow_right_1,
                      size: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                  ),
                  _AccountPill(
                    name: _accountName(ref, context.l10n, transfer.toAccountId),
                    style: theme.textTheme.labelLarge!,
                  ),
                  const Spacer(),
                  Text(
                    DateFormat.Hm().format(transfer.date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Amount row
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${transfer.fromCurrency.code} ${_fmt(transfer.amountFrom)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!isSameCurrency) ...[
                        const SizedBox(height: 2),
                        Text(
                          '→ ${transfer.toCurrency.code} ${_fmt(transfer.amountTo)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              // Comment
              if (transfer.comment != null) ...[
                const SizedBox(height: 10),
                Divider(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  height: 1,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Iconsax.note_text,
                      size: 13,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.35,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        transfer.comment!,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TransferDetailSheet(transfer: transfer),
    );
  }

  String _fmt(double v) => NumberFormat('#,##0.00').format(v);
}

/// Current name of the account, which may have been renamed or deleted
/// since the transfer was made.
String _accountName(WidgetRef ref, AppLocalizations l10n, String accountId) =>
    ref.watch(accountByIdProvider(accountId))?.name ?? l10n.deletedAccount;

// ── Account Pill ──────────────────────────────────────────────────────────────

class _AccountPill extends StatelessWidget {
  const _AccountPill({required this.name, required this.style});
  final String name;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 5),
          Text(name, style: style),
        ],
      ),
    );
  }
}

// ── Detail Bottom Sheet ───────────────────────────────────────────────────────

class _TransferDetailSheet extends ConsumerWidget {
  const _TransferDetailSheet({required this.transfer});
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
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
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
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Iconsax.arrow_swap_horizontal,
              color: theme.colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 14),

          // Amount
          Text(
            '${transfer.fromCurrency.code} ${NumberFormat('#,##0.00').format(transfer.amountFrom)}',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${DateFormat.MMMMEEEEd().format(transfer.date)} · '
            '${DateFormat.Hm().format(transfer.date)}',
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
                  value: _accountName(
                    ref,
                    context.l10n,
                    transfer.fromAccountId,
                  ),
                ),
                _DetailRow(
                  label: context.l10n.to,
                  value: _accountName(ref, context.l10n, transfer.toAccountId),
                ),
                _DetailRow(
                  label: context.l10n.received,
                  value:
                      '${transfer.toCurrency.code} ${NumberFormat('#,##0.00').format(transfer.amountTo)}',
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
      child: Row(
        children: [
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
          ),
          const Spacer(),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
