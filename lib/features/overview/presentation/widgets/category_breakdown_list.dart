import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/overview/domain/month_summary.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:flutter/material.dart';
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
            ).textTheme.titleSmall!.copyWith(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final total in totals)
          _CategoryRow(total: total, currency: currency),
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
    final theme = Theme.of(context);
    final category = ref.watch(categoryByIdProvider(total.categoryId));
    final color = (category?.iconColor ?? Colors.grey).readable(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
                ? Icon(Iconsax.category, size: 22, color: color)
                : SvgPicture.asset(
                    category.iconName,
                    height: 22,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category?.displayTitle(context.l10n) ?? '',
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      MoneyFormat.format(total.amount, currency),
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: AnimatedProgressBar(
                        value: total.share,
                        minHeight: 6,
                        radius: 4,
                        color: color,
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${(total.share * 100).round()}%',
                        textAlign: TextAlign.right,
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
