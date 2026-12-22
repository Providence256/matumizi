import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/features/debts/presentation/debt_controller.dart';
import 'package:matumizi/src/common_widgets/menu_group.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/debts/data/debts_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/debts/presentation/widgets/debt_card.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/debts/presentation/widgets/debt_summary_card.dart';
import 'package:matumizi/src/features/debts/presentation/widgets/debt_payment_row.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/debts/presentation/widgets/repayment_sheet.dart';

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
      // In front of the bottom navigation bar, not inside the tab.
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => RepaymentSheet(progress: progress),
    );
    if (result == null) return;
    await _addPayment(ref, result.amount, result.note);
  }

  Future<void> _addPayment(WidgetRef ref, double amount, String note) {
    return ref
        .read(debtControllerProvider.notifier)
        .addPayment(debtId: debtId, amount: amount, note: note);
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
    final deleted = await ref
        .read(debtControllerProvider.notifier)
        .deleteDebt(debt.id);
    if (deleted && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      debtControllerProvider,
      (_, next) => next.showToastOnError(context),
    );
    final l10n = context.l10n;
    final progress = ref.watch(debtProvider(debtId));

    // Deleted (here or on another phone) or still loading.
    if (progress == null) {
      return Scaffold(appBar: AppBar(), body: const SkeletonDetails());
    }

    final debt = progress.debt;
    final color = progress.isSettled
        ? context.palette.neutral
        : debtColor(context, debt.direction);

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
            icon: Icon(Iconsax.trash, color: context.palette.danger),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          // Who, how much is left, by when: on a wash of the debt's colour.
          FadeSlideIn(
            child: DebtSummaryCard(progress: progress, color: color),
          ),
          const SizedBox(height: 16),
          if (!progress.isSettled)
            FadeSlideIn(
              index: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () => _repay(context, ref, progress),
                    icon: const Icon(Iconsax.money_recive),
                    label: Text(l10n.recordRepayment),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () =>
                        _addPayment(ref, progress.remaining, l10n.debtSettled),
                    icon: const Icon(Iconsax.tick_circle),
                    label: Text(l10n.settleDebt),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          if (progress.payments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.noRepayments,
                textAlign: TextAlign.center,
                style: context.textStyles.itemMutedLarge,
              ),
            )
          else
            FadeSlideIn(
              index: 2,
              child: MenuGroup(
                title: l10n.repayments,
                children: [
                  for (final p in progress.payments)
                    DebtPaymentRow(
                      payment: p,
                      currency: debt.currency,
                      color: color,
                      onDelete: () => ref
                          .read(debtControllerProvider.notifier)
                          .deletePayment(p.id),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
