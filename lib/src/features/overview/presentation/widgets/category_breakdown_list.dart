import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/overview/domain/month_summary.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';

/// Amount and share of each category, biggest first.
class CategoryBreakdownList extends StatelessWidget {
  const CategoryBreakdownList({
    super.key,
    required this.totals,
    required this.currency,
    required this.emptyText,
  });

  final List<CategoryTotal> totals;
  final Currency currency;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            emptyText,
            style: Theme.of(
              context,
            ).textTheme.titleSmall!.copyWith(color: context.palette.neutral),
          ),
        ),
      );
    }

    return Column(
      spacing: 14,
      children: [
        for (final (i, total) in totals.indexed)
          FadeSlideIn(
            index: i,
            child: _CategoryRow(total: total, currency: currency),
          ),
      ],
    );
  }
}

class _CategoryRow extends ConsumerWidget {
  const _CategoryRow({required this.total, required this.currency});

  final CategoryTotal total;
  final Currency currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryByIdProvider(total.categoryId));
    final color = (category?.iconColor ?? context.palette.neutral).readable(
      context,
    );

    return Row(
      spacing: 12,
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.palette.tint(color, Tint.badge),
            borderRadius: BorderRadius.circular(13),
          ),
          child: category == null
              ? Icon(Iconsax.category, size: 20, color: color)
              : SvgPicture.asset(
                  category.iconName,
                  height: 20,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 7,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      category?.displayTitle(context.l10n) ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.itemTitleSmall,
                    ),
                  ),
                  Text(
                    MoneyFormat.format(total.amount, currency),
                    style: context.textStyles.itemAmountSmall,
                  ),
                ],
              ),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: ItemProgressBar(value: total.share, color: color),
                  ),
                  ItemPill(
                    text: '${(total.share * 100).round()}%',
                    color: color,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
