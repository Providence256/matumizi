import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.iconName,
    required this.color,
    this.onTap,
    required this.label,
    this.isSelected = false,
  });

  final String label;
  final String iconName;
  final Color color;
  final VoidCallback? onTap;
  final bool isSelected;

  static const iconSize = 55.0;
  static const labelFontSize = 12.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: CategoryCard.iconSize,
            height: CategoryCard.iconSize,
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isSelected
                  ? color
                  : Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(15),
            ),
            child: SvgPicture.asset(
              iconName,
              colorFilter: ColorFilter.mode(
                isSelected ? Colors.white : color,
                BlendMode.srcIn,
              ),
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 4),
          CategoryLabel(label, color: color),
        ],
      ),
    );
  }
}

class CreateCategoryButton extends StatelessWidget {
  const CreateCategoryButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: CategoryCard.iconSize,
            height: CategoryCard.iconSize,
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(50),
            ),
            child: SvgPicture.asset(
              AppAssets.plus,
              colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 4),
          CategoryLabel(context.l10n.create, color: AppColors.primaryColor),
        ],
      ),
    );
  }
}

/// A category name under its icon, on two lines at most. A word wider than
/// the cell ("Alimentation") gets a slightly smaller font rather than being
/// cut in two ("Alimenta / tion").
class CategoryLabel extends StatelessWidget {
  const CategoryLabel(this.label, {super.key, required this.color});

  final String label;
  final Color color;

  /// Smallest size actually drawn on screen, after the text size setting.
  static const _minShownSize = 9.0;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.titleSmall!.copyWith(
      color: color,
      fontSize: CategoryCard.labelFontSize,
      height: 1.3,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        var fontSize = CategoryCard.labelFontSize;
        final textScaler = MediaQuery.textScalerOf(context);
        final minFontSize = _minShownSize / textScaler.scale(1);
        for (final word in label.split(' ')) {
          final painter = TextPainter(
            text: TextSpan(text: word, style: base),
            textDirection: Directionality.of(context),
            textScaler: textScaler,
            maxLines: 1,
          )..layout();
          // 95 %: right at the limit, rounding still broke the word.
          final room = constraints.maxWidth * 0.95;
          if (painter.width > room) {
            final fitting = CategoryCard.labelFontSize * room / painter.width;
            if (fitting < fontSize) fontSize = fitting;
          }
          painter.dispose();
        }

        return Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: base.copyWith(
            fontSize: fontSize < minFontSize ? minFontSize : fontSize,
          ),
        );
      },
    );
  }
}
