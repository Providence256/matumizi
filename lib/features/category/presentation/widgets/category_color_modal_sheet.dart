import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryColorModalSheet extends ConsumerWidget {
  const CategoryColorModalSheet({
    super.key,
    required this.selectedColor,
    this.onSelectedColor,
  });
  final Color selectedColor;
  final ValueChanged<Color>? onSelectedColor;

  void _selectColor(Color color) {
    onSelectedColor?.call(color);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.allColors;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 10),
          Text(
            context.l10n.selectCategoryColor,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          GridView.builder(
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
        ],
      ),
    );
  }
}
