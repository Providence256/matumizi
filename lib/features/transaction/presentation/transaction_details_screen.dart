import 'dart:io';

import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/core/storage/attachment_storage.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/photo_viewer.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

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
              icon: const Icon(Iconsax.trash, color: Colors.red),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: transaction.when(
        // Deleted, here or on another phone.
        data: (t) =>
            t == null ? const SizedBox.shrink() : _Details(transaction: t),
        error: (e, _) => Center(child: Text(errorMessage(e, l10n))),
        loading: () => const SkeletonDetails(),
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final t = transaction;
    final category = ref.watch(categoryByIdProvider(t.categoryId));
    final account = ref.watch(accountByIdProvider(t.accountId));
    final storage = ref.watch(attachmentStorageProvider);
    final isIncome = t.type == TransactionType.income;
    final amountColor = isIncome ? Colors.green : Colors.red;
    final iconColor = (category?.iconColor ?? Colors.grey).readable(context);
    final foreign = t.transactionCurrency;
    final hasTime = t.date.hour != 0 || t.date.minute != 0;
    final photos = [for (final path in t.images) storage.resolve(path)];
    final comment = t.comment?.trim() ?? '';

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: category == null
                ? Icon(Iconsax.category, size: 40, color: iconColor)
                : SvgPicture.asset(
                    category.iconName,
                    height: 40,
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          category?.displayTitle(l10n) ?? '',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${isIncome ? '+' : '-'} '
              '${MoneyFormat.format(t.amountInAccountCurr, t.accountCurrency)}',
              style: theme.textTheme.headlineMedium!.copyWith(
                color: amountColor,
              ),
            ),
          ),
        ),
        if (foreign != null &&
            t.amountInTransactionCurr != null &&
            foreign.code != t.accountCurrency.code)
          Text(
            '${l10n.originalAmount} : '
            '${MoneyFormat.format(t.amountInTransactionCurr!, foreign)}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
          ),
        const SizedBox(height: 24),
        _InfoCard(
          rows: [
            _InfoRow(
              icon: isIncome ? Iconsax.arrow_down : Iconsax.arrow_up_3,
              label: l10n.transactionType,
              value: isIncome ? l10n.incomeLabel : l10n.expenseLabel,
            ),
            _InfoRow(
              icon: Iconsax.calendar_1,
              label: l10n.date,
              value: [
                DateFormat.yMMMMEEEEd().format(t.date),
                if (hasTime) DateFormat.Hm().format(t.date),
              ].join(' · '),
            ),
            _InfoRow(
              icon: Iconsax.wallet_3,
              label: l10n.account,
              value: account?.name ?? l10n.deletedAccount,
            ),
            if (t.recurringId != null)
              _InfoRow(
                icon: Iconsax.repeat,
                label: l10n.recurringBadge,
                value: l10n.fromRecurring,
              ),
            if (comment.isNotEmpty)
              _InfoRow(
                icon: Iconsax.note_1,
                label: l10n.comment,
                value: comment,
              ),
          ],
        ),
        if (photos.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l10n.photos, style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var i = 0; i < photos.length; i++)
                Semantics(
                  button: true,
                  label: l10n.photoCounter(i + 1, photos.length),
                  child: GestureDetector(
                    onTap: () => Navigator.of(
                      context,
                    ).push(PhotoViewer.route(photos: photos, initialIndex: i)),
                    child: Hero(
                      tag: photos[i],
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        // Attachments stay on the phone that added them.
                        child: File(photos[i]).existsSync()
                            ? Image.file(
                                File(photos[i]),
                                fit: BoxFit.cover,
                                // Small decode for a thumbnail.
                                cacheWidth: 300,
                                errorBuilder: (_, _, _) => const MissingPhoto(),
                              )
                            : const MissingPhoto(),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 56,
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
