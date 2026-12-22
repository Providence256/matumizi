import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class AccountColorWidget extends StatelessWidget {
  const AccountColorWidget({
    super.key,
    this.selectedColor,
    this.onSelectedColor,
  });

  final Color? selectedColor;
  final ValueChanged<Color>? onSelectedColor;

  void _selectColor(Color color) {
    onSelectedColor?.call(color);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.allColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.accountColor,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: colors.length,
            itemBuilder: (context, index) {
              final color = colors[index];
              final isSelected = selectedColor == color;
              // Grows a little, gets a ring and a tick when chosen.
              return PressableScale(
                scale: 0.9,
                child: GestureDetector(
                  onTap: () => _selectColor(color),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.all(isSelected ? 3 : 0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color.withValues(alpha: isSelected ? 1 : 0),
                        width: 2,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: AnimatedScale(
                        scale: isSelected ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: context.palette.onAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
