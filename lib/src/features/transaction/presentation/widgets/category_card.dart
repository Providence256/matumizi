import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iconsax/iconsax.dart';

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
    return Semantics(
      button: true,
      selected: isSelected,
      child: PressableScale(
        scale: 0.92,
        child: GestureDetector(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: Column(
            children: [
              // Tinted in the category's colour; filled with it when chosen.
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: CategoryCard.iconSize,
                height: CategoryCard.iconSize,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color
                      : context.palette.tint(color, Tint.badge),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: SvgPicture.asset(
                  iconName,
                  colorFilter: ColorFilter.mode(
                    isSelected ? context.palette.onAccent : color,
                    BlendMode.srcIn,
                  ),
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 4),
              CategoryLabel(
                label,
                color: isSelected
                    ? color
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Create": an outlined tile with a plus, in the brand colour.
class CreateCategoryButton extends StatelessWidget {
  const CreateCategoryButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return PressableScale(
      scale: 0.92,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: CategoryCard.iconSize,
              height: CategoryCard.iconSize,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: primary.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Icon(Iconsax.add, color: primary, size: 26),
            ),
            const SizedBox(height: 4),
            CategoryLabel(context.l10n.create, color: primary),
          ],
        ),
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
    final base = context.textStyles.categoryLabel.copyWith(color: color);

    return LayoutBuilder(
      builder: (context, constraints) {
        var fontSize = base.fontSize!;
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
            final fitting = base.fontSize! * room / painter.width;
            if (fitting < fontSize) fontSize = fitting;
          }
          painter.dispose();
        }

        return Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          // Shrunk to the size computed above.
          style: base.apply(
            fontSizeFactor:
                (fontSize < minFontSize ? minFontSize : fontSize) /
                base.fontSize!,
          ),
        );
      },
    );
  }
}
