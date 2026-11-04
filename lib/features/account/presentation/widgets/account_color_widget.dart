import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';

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
    final allColors = AppColors.allColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.accountColor,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Container(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: allColors.length,
            itemBuilder: (context, index) {
              final color = allColors[index];
              final isSelected = selectedColor == color;
              return GestureDetector(
                onTap: () => _selectColor(color),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.onSurface
                          : Colors.transparent,
                      width: 3,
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
