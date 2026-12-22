import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/common_widgets/empty_screen_widget.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
                separatorBuilder: (_, _) => const SizedBox(height: 12),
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
    final category = ref.watch(categoryByIdProvider(series.categoryId));
    final color = (category?.iconColor ?? context.palette.neutral).readable(
      context,
    );
    final comment = series.comment?.trim() ?? '';
    final isIncome = series.type == TransactionType.income;

    final status = !series.isActive
        ? l10n.seriesPaused
        : series.isEnded
        ? l10n.seriesEnded
        : l10n.nextOn(DateFormat.yMMMd().format(series.nextDue));

    final running = series.isActive && !series.isEnded;
    final amount =
        '${isIncome ? '+' : '-'} ${MoneyFormat.format(series.amountInAccountCurr, series.accountCurrency)}';

    // Paused or ended: faded, with its state in a pill.
    return Opacity(
      opacity: running ? 1 : 0.6,
      child: ItemCard(
        onTap: () =>
            context.pushNamed(AppRoute.editRecurring.name, extra: series),
        color: color,
        badge: category == null
            ? const Icon(Iconsax.repeat)
            : SvgPicture.asset(
                category.iconName,
                height: 22,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
        title: comment.isNotEmpty
            ? comment
            : category?.displayTitle(context.l10n) ?? '',
        subtitle: series.frequency.every(l10n, series.interval),
        trailing: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.34,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              amount,
              style: context.textStyles.itemAmountMedium.copyWith(
                color: isIncome
                    ? context.palette.income
                    : context.palette.expense,
              ),
            ),
          ),
        ),
        children: [
          Row(
            spacing: 6,
            children: [
              Icon(
                running ? Iconsax.calendar_1 : Iconsax.pause_circle,
                size: 15,
                color: context.textStyles.itemMuted.color,
              ),
              Expanded(
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.itemMuted.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
