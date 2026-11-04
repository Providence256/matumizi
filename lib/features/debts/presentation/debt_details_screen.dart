import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/debts/data/debts_repository.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/debts/presentation/widgets/debt_card.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

/// One debt: what is left, repayments, and their history.
class DebtDetailsScreen extends ConsumerWidget {
  const DebtDetailsScreen({super.key, required this.debtId});

  final String debtId;

  Future<void> _repay(
    BuildContext context,
    WidgetRef ref,
    DebtProgress progress,
  ) async {
    final result = await showModalBottomSheet<({double amount, String note})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RepaymentSheet(progress: progress),
    );
    if (result == null) return;
    await _addPayment(ref, result.amount, result.note);
  }

  Future<void> _addPayment(WidgetRef ref, double amount, String note) {
    return ref
        .read(debtsRepositoryProvider)
        .addPayment(
          DebtPayment(
            id: const Uuid().v4(),
            debtId: debtId,
            amount: amount,
            date: DateTime.now(),
            note: note.isEmpty ? null : note,
          ),
        );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Debt debt) async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: l10n.deleteDebt,
        subTitle: l10n.deleteDebtMessage(debt.person),
        icon: Iconsax.trash,
        actionTitle: l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;
    await ref.read(debtsRepositoryProvider).deleteDebt(debt.id);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final progress = ref.watch(debtProvider(debtId));

    // Deleted (here or on another phone) or still loading.
    if (progress == null) {
      return Scaffold(appBar: AppBar(), body: const SkeletonDetails());
    }

    final debt = progress.debt;
    final now = DateTime.now();
    final color = progress.isSettled ? Colors.grey : debtColor(debt.direction);
    final dateFormat = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l10n.editDebt,
            onPressed: () => context.pushNamed(AppRoute.debt.name, extra: debt),
            icon: const Icon(Iconsax.edit_2),
          ),
          IconButton(
            tooltip: l10n.deleteDebt,
            onPressed: () => _delete(context, ref, debt),
            icon: const Icon(Iconsax.trash, color: Colors.red),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
        children: [
          Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Text(
                initialsOf(debt.person),
                style: theme.textTheme.headlineSmall!.copyWith(color: color),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            debt.direction == DebtDirection.lent
                ? l10n.debtOwesYou(debt.person)
                : l10n.debtYouOwe(debt.person),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                MoneyFormat.format(progress.remaining, debt.currency),
                style: theme.textTheme.headlineMedium!.copyWith(color: color),
              ),
            ),
          ),
          Text(
            l10n.debtRemainingOf(
              MoneyFormat.format(progress.remaining, debt.currency),
              MoneyFormat.format(debt.amount, debt.currency),
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          AnimatedProgressBar(value: progress.ratio, color: color),
          const SizedBox(height: 8),
          Text(
            debtStatus(progress, l10n, now),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall!.copyWith(
              color: progress.isOverdue(now) ? Colors.red : null,
            ),
          ),
          if (debt.note != null) ...[
            const SizedBox(height: 8),
            Text(
              debt.note!,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
            ),
          ],
          const SizedBox(height: 20),
          if (!progress.isSettled)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: color),
                  onPressed: () => _repay(context, ref, progress),
                  icon: const Icon(Iconsax.money_recive),
                  label: Text(l10n.recordRepayment),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _addPayment(ref, progress.remaining, l10n.debtSettled),
                  icon: const Icon(Iconsax.tick_circle),
                  label: Text(l10n.settleDebt),
                ),
              ],
            ),
          const SizedBox(height: 28),
          Text(l10n.repayments, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (progress.payments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.noRepayments,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
              ),
            ),
          for (final p in progress.payments)
            Dismissible(
              key: ValueKey(p.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) =>
                  ref.read(debtsRepositoryProvider).deletePayment(p.id),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 16),
                color: Colors.red.shade400,
                child: const Icon(Iconsax.trash, color: Colors.white),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Iconsax.money_recive, color: color),
                title: Text(
                  p.note ?? dateFormat.format(p.date),
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: p.note == null
                    ? null
                    : Text(
                        dateFormat.format(p.date),
                        style: theme.textTheme.titleSmall,
                      ),
                trailing: Text(
                  MoneyFormat.format(p.amount, debt.currency),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Amount + note of a repayment; at most what is left.
class _RepaymentSheet extends StatefulWidget {
  const _RepaymentSheet({required this.progress});

  final DebtProgress progress;

  @override
  State<_RepaymentSheet> createState() => _RepaymentSheetState();
}

class _RepaymentSheetState extends State<_RepaymentSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _confirm() {
    final l10n = context.l10n;
    final amount = double.tryParse(_amount.text.replaceAll(',', '.'));
    final error = amount == null || amount < 0.01
        ? l10n.errorAmountMin
        : amount > widget.progress.remaining + 0.001
        ? l10n.errorRepayTooMuch
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop((amount: amount!, note: _note.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            l10n.recordRepayment,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: widget.progress.remaining.toStringAsFixed(2),
              suffixText: widget.progress.debt.currency.code,
              errorText: _error,
            ),
            onSubmitted: (_) => _confirm(),
          ),
          TextField(
            controller: _note,
            decoration: InputDecoration(hintText: l10n.addNoteHint),
          ),
          FilledButton(onPressed: _confirm, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
