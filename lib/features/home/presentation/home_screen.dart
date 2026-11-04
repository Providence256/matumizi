import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/common/widgets/title_widget.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/home/presentation/widgets/empty_container.dart';
import 'package:expense_tracker/features/home/presentation/widgets/home_dashboard.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/format_date_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _recentCount = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionList = ref.watch(transactionListProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          // Bottom padding keeps the last row above the centre button.
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FadeSlideIn(child: HomeHeader()),
              const SizedBox(height: 20),
              const FadeSlideIn(index: 1, child: BalanceHero()),
              const SizedBox(height: 22),
              const FadeSlideIn(index: 2, child: QuickActions()),
              SizedBox(height: 24),
              TitleWidget(
                title: context.l10n.transactionsTitle,
                showSeeAllButton: true,
                onSeeAll: () =>
                    context.pushNamed(AppRoute.allTransactions.name),
              ),
              const SizedBox(height: 12),
              transactionList.when(
                data: (transactions) => transactions.isEmpty
                    ? EmptyContainer()
                    // The full, searchable list is behind "See All".
                    : TransactionList(
                        transactions: transactions.take(_recentCount).toList(),
                      ),
                error: (e, st) =>
                    Center(child: Text(errorMessage(e, context.l10n))),
                loading: () => const SkeletonList(count: 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TransactionList extends StatelessWidget {
  const TransactionList({super.key, required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) => FadeSlideIn(
        index: index,
        child: TransactionTile(transaction: transactions[index]),
      ),
    );
  }
}

/// A transaction row: tap for its details, swipe left to delete.
class TransactionTile extends ConsumerWidget {
  const TransactionTile({super.key, required this.transaction});

  final Transaction transaction;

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
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Iconsax.trash, color: Colors.white),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.pushNamed(
          AppRoute.transactionDetails.name,
          extra: transaction.id,
        ),
        child: PressableScale(child: TransactionItem(transaction: transaction)),
      ),
    );
  }
}

class TransactionItem extends ConsumerWidget {
  const TransactionItem({super.key, required this.transaction});

  final Transaction transaction;

  Widget transactionType(BuildContext context, TransactionType type) {
    if (type.name == TransactionType.income.name) {
      return Text(
        '+ ${MoneyFormat.format(transaction.amountInAccountCurr, transaction.accountCurrency)}',
        style: Theme.of(
          context,
        ).textTheme.titleSmall!.copyWith(color: Colors.green),
      );
    }

    return Text(
      '- ${MoneyFormat.format(transaction.amountInAccountCurr, transaction.accountCurrency)}',
      style: Theme.of(
        context,
      ).textTheme.titleSmall!.copyWith(color: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formattedDate = ref.watch(formatDateProvider(transaction.date));
    // Looked up by id so renamed/recoloured categories show their current look.
    final category = ref.watch(categoryByIdProvider(transaction.categoryId));
    final iconColor = (category?.iconColor ?? Colors.grey).readable(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 7, horizontal: 10),
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 8,
        children: [
          // 3/5 for the category and date, at most 2/5 for the amount: with
          // equal shares, "Courses" and the date were cut to a few letters.
          Expanded(
            flex: 3,
            child: Row(
              spacing: 15,
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: category == null
                      ? Icon(Iconsax.category, size: 25, color: iconColor)
                      : SvgPicture.asset(
                          height: 25,
                          fit: BoxFit.cover,
                          category.iconName,
                          colorFilter: ColorFilter.mode(
                            iconColor,
                            BlendMode.srcIn,
                          ),
                        ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category?.displayTitle(context.l10n) ?? '',
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        spacing: 4,
                        children: [
                          // Flexible: a large amount leaves this column narrow.
                          Flexible(
                            child: Text(
                              formattedDate,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall!
                                  .copyWith(color: AppColors.darkGreyText),
                            ),
                          ),
                          // Generated by a recurring series.
                          if (transaction.recurringId != null)
                            Icon(
                              Iconsax.repeat,
                              size: 13,
                              color: AppColors.darkGreyText,
                              semanticLabel: context.l10n.recurringBadge,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Large amounts shrink instead of overflowing the row.
          Flexible(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: transactionType(context, transaction.type),
            ),
          ),
        ],
      ),
    );
  }
}
