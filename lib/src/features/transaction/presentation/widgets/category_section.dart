import 'package:matumizi/src/common_widgets/picker_field.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/category/presentation/widgets/add_category_navigator.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iconsax/iconsax.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({
    super.key,
    required this.category,
    required this.type,
  });
  final Category? category;
  final TransactionType type;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    final color = category == null
        ? Theme.of(context).colorScheme.primary
        : category.iconColor.readable(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          context.l10n.category,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        PickerField(
          color: color,
          value: category?.displayTitle(context.l10n),
          placeholder: context.l10n.selectCategory,
          leading: category == null
              ? const Icon(Iconsax.category)
              : SvgPicture.asset(
                  category.iconName,
                  height: 20,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
          onTap: () => showCupertinoModalBottomSheet(
            context: context,
            // In front of the bottom navigation bar, not inside the tab.
            useRootNavigator: true,
            builder: (context) => AddCategoryNavigator(
              initialRoute: AddCategoryRoutes.selectCategory,
              type: type,
            ),
          ),
        ),
      ],
    );
  }
}
