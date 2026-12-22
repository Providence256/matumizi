import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_details_body.dart';

/// The transaction with this id, kept up to date (an edit shows at once);
/// null once deleted.
final transactionByIdProvider = Provider.autoDispose
    .family<AsyncValue<Transaction?>, String>((ref, id) {
      return ref
          .watch(transactionListProvider)
          .whenData((list) => list.where((t) => t.id == id).firstOrNull);
    });

/// Everything about one transaction, with its photos; edit and delete from
/// the app bar.
class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({super.key, required this.transactionId});

  final String transactionId;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Transaction transaction,
  ) async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: l10n.deleteTransaction,
        subTitle: l10n.deleteTransactionMessage,
        icon: Iconsax.trash,
        actionTitle: l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;
    try {
      await ref
          .read(transactionSaveProvider.notifier)
          .deleteTransaction(transaction);
      if (context.mounted) context.pop();
    } catch (e) {
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        title: Text(errorMessage(e, l10n)),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.bottomRight,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final transaction = ref.watch(transactionByIdProvider(transactionId));

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (transaction.value != null) ...[
            IconButton(
              tooltip: l10n.edit,
              onPressed: () => context.pushNamed(
                AppRoute.transaction.name,
                extra: transaction.value,
              ),
              icon: const Icon(Iconsax.edit_2),
            ),
            IconButton(
              tooltip: l10n.deleteTransaction,
              onPressed: () => _delete(context, ref, transaction.value!),
              icon: Icon(Iconsax.trash, color: context.palette.danger),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: transaction.when(
        // Deleted, here or on another phone.
        data: (t) => t == null
            ? const SizedBox.shrink()
            : TransactionDetailsBody(transaction: t),
        error: (e, _) => Center(child: Text(errorMessage(e, l10n))),
        loading: () => const SkeletonDetails(),
      ),
    );
  }
}
