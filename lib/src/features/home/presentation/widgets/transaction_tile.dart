import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/utils/time_of_day_x.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/utils/format_date_provider.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

/// A transaction row: tap for its details, swipe left to delete.
class TransactionTile extends ConsumerWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.showTime = false,
    this.grouped = false,
  });

  final Transaction transaction;

  /// The time instead of the date: under a day's header.
  final bool showTime;

  /// A row inside a card shared with other rows (see [TransactionItem]).
  final bool grouped;

  /// Asks for confirmation, then deletes. Returns whether it was deleted so
  /// the swiped row only disappears on success.
  Future<bool> _confirmAndDelete(BuildContext context, WidgetRef ref) async {
    // Read before the awaits: the row may be gone by then.
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: context.l10n.deleteTransaction,
        subTitle: context.l10n.deleteTransactionMessage,
        icon: Iconsax.trash,
        actionTitle: context.l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return false;

    try {
      await ref
          .read(transactionSaveProvider.notifier)
          .deleteTransaction(transaction);
      return true;
    } catch (e) {
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        title: Text(errorMessage(e, l10n)),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.bottomRight,
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmAndDelete(context, ref),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        // Grouped: the shared card clips the row, so no corners of its own.
        margin: grouped ? null : const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: context.palette.dismiss,
          borderRadius: grouped ? null : BorderRadius.circular(18),
        ),
        child: Icon(Iconsax.trash, color: context.palette.onAccent),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.openDetail(
          AppRoute.transactionDetails.name,
          extra: transaction.id,
        ),
        child: PressableScale(
          scale: grouped ? 0.98 : 0.97,
          child: TransactionItem(
            transaction: transaction,
            showTime: showTime,
            grouped: grouped,
          ),
        ),
      ),
    );
  }
}

class TransactionItem extends ConsumerWidget {
  const TransactionItem({
    super.key,
    required this.transaction,
    this.showTime = false,
    this.grouped = false,
  });

  final Transaction transaction;

  /// The time instead of the date: under a day's header.
  final bool showTime;

  /// No card of its own: the row sits in a card shared with the other rows
  /// of the same day.
  final bool grouped;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formattedDate = ref.watch(formatDateProvider(transaction.date));
    // Looked up by id so renamed/recoloured categories show their current look.
    final category = ref.watch(categoryByIdProvider(transaction.categoryId));
    final iconColor = (category?.iconColor ?? context.palette.neutral).readable(
      context,
    );
    final income = transaction.type == TransactionType.income;
    final comment = transaction.comment?.trim() ?? '';
    // "Café avec Marie · 10:42", or the date alone. No time for a bare day
    // (saved before dates kept theirs): 00:00 would be made up.
    final detail = [
      if (comment.isNotEmpty) comment,
      if (!showTime)
        formattedDate
      else if (transaction.date.hasTimeOfDay)
        DateFormat.Hm().format(transaction.date),
    ].join(' · ');
    final amount = MoneyFormat.format(
      transaction.amountInAccountCurr,
      transaction.accountCurrency,
    );

    return Container(
      padding: grouped
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
          : const EdgeInsets.all(12),
      margin: grouped ? null : const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: grouped ? null : BorderRadius.circular(18),
        border: grouped ? null : Border.all(color: context.palette.cardBorder),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.palette.tint(iconColor, Tint.badge),
              borderRadius: BorderRadius.circular(14),
            ),
            child: category == null
                ? Icon(Iconsax.category, size: 22, color: iconColor)
                : SvgPicture.asset(
                    category.iconName,
                    height: 22,
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  ),
          ),
          // The texts first: the amount takes at most two fifths and
          // shrinks, so "Courses" and its date are never cut short.
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  category?.displayTitle(context.l10n) ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.itemTitleSmall,
                ),
                Row(
                  spacing: 4,
                  children: [
                    Flexible(
                      child: Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.itemMuted,
                      ),
                    ),
                    // Generated by a recurring series.
                    if (transaction.recurringId != null)
                      Icon(
                        Iconsax.repeat,
                        size: 13,
                        color: context.textStyles.itemMuted.color,
                        semanticLabel: context.l10n.recurringBadge,
                      ),
                  ],
                ),
              ],
            ),
          ),
          Flexible(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                income ? '+ $amount' : '- $amount',
                style: context.textStyles.itemAmountSmall.copyWith(
                  color: income
                      ? context.palette.income
                      : context.palette.expense,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
