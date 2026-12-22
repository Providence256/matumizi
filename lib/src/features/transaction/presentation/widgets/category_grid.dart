import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/category_card.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryGrid extends ConsumerWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    this.selectedCategory,
    required this.onCategorySelect,
    required this.onCreateTap,
  });
  final List<Category> categories;
  final Category? selectedCategory;
  final ValueChanged<Category> onCategorySelect;
  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limit = categories.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final crossAxisSpacing = maxWidth * 0.03;

        return GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: crossAxisSpacing,
            // Icon + two lines of label, whatever the text size: a fixed
            // ratio cut long names ("Alimentation") without an ellipsis.
            mainAxisExtent:
                CategoryCard.iconSize +
                4 +
                MediaQuery.textScalerOf(
                      context,
                    ).scale(CategoryCard.labelFontSize) *
                    1.5 *
                    2,
          ),
          itemCount: limit + 1,
          itemBuilder: (context, index) {
            if (index == limit) {
              return CreateCategoryButton(onTap: onCreateTap);
            }

            final category = categories[index];
            final isSelected = selectedCategory?.id == category.id;

            return CategoryCard(
              iconName: category.iconName,
              color: category.iconColor.readable(context),
              label: category.displayTitle(context.l10n),
              isSelected: isSelected,
              onTap: () => onCategorySelect(category),
            );
          },
        );
      },
    );
  }
}
