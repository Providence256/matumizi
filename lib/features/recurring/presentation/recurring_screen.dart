import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/empty_screen_widget.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/recurring/data/recurring_repository.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/l10n/enum_labels.dart';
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

/// Every recurring series, soonest first.
class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final seriesAsync = ref.watch(recurringListProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.recurringTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: seriesAsync.when(
        data: (series) => series.isEmpty
            ? EmptyScreenWidget(
                title: l10n.noRecurringYet,
                subTitle: l10n.noRecurringSubtitle,
                icon: Iconsax.repeat,
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                itemCount: series.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) => FadeSlideIn(
                  index: index,
                  child: _SeriesTile(series: series[index]),
                ),
              ),
        error: (e, _) => Center(child: Text(errorMessage(e, l10n))),
        loading: () => SkeletonList.cards(count: 5, height: 76),
      ),
    );
  }
}

class _SeriesTile extends ConsumerWidget {
  const _SeriesTile({required this.series});

  final RecurringTransaction series;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final category = ref.watch(categoryByIdProvider(series.categoryId));
    final color = (category?.iconColor ?? Colors.grey).readable(context);
    final comment = series.comment?.trim() ?? '';
    final isIncome = series.type == TransactionType.income;

    final status = !series.isActive
        ? l10n.seriesPaused
        : series.isEnded
        ? l10n.seriesEnded
        : l10n.nextOn(DateFormat.yMMMd().format(series.nextDue));

    return Opacity(
      opacity: series.isActive && !series.isEnded ? 1 : 0.55,
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () =>
              context.pushNamed(AppRoute.editRecurring.name, extra: series),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: category == null
                      ? Icon(Iconsax.repeat, color: color)
                      : SvgPicture.asset(
                          category.iconName,
                          height: 24,
                          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                        ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        comment.isNotEmpty
                            ? comment
                            : category?.displayTitle(context.l10n) ?? '',
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${series.frequency.every(l10n, series.interval)} · $status',
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${isIncome ? '+' : '-'} ${MoneyFormat.format(series.amountInAccountCurr, series.accountCurrency)}',
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: isIncome ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
