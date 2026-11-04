import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/category/presentation/add_category_screen.dart';
import 'package:expense_tracker/features/category/presentation/widgets/add_category_navigator.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          context.l10n.category,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        IconBorderContainer(
          title: category == null
              ? context.l10n.selectCategory
              : category!.displayTitle(context.l10n),
          titleColor: category == null
              ? Theme.of(context).colorScheme.primary
              : category!.iconColor.readable(context),
          onTap: () async {
            // Otherwise the amount field gets the focus back on close and
            // its keyboard hides the Save button.
            FocusManager.instance.primaryFocus?.unfocus();
            showCupertinoModalBottomSheet(
              context: context,
              builder: (context) {
                return AddCategoryNavigator(
                  initialRoute: AddCataegoryRoutes.selectCategory,
                  type: type,
                );
              },
            );
          },
          child: SvgPicture.asset(
            category == null ? AppAssets.airplane : category!.iconName,
            height: 25,
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              category == null
                  ? Theme.of(context).colorScheme.primary
                  : category!.iconColor.readable(context),
              BlendMode.srcIn,
            ),
          ),
        ),
      ],
    );
  }
}
