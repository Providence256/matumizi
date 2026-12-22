import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/choice_feedback.dart';
import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class CategoryColorModalSheet extends StatefulWidget {
  const CategoryColorModalSheet({
    super.key,
    required this.selectedColor,
    this.onSelectedColor,
  });
  final Color selectedColor;
  final ValueChanged<Color>? onSelectedColor;

  @override
  State<CategoryColorModalSheet> createState() =>
      _CategoryColorModalSheetState();
}

class _CategoryColorModalSheetState extends State<CategoryColorModalSheet> {
  late Color _selected = widget.selectedColor;
  bool _choosing = false;

  Future<void> _select(Color color) async {
    // A second tap during the pause would close the sheet twice.
    if (_choosing) return;
    _choosing = true;
    setState(() => _selected = color);
    await confirmChoice(context);
    if (mounted) widget.onSelectedColor?.call(color);
  }

  @override
  Widget build(BuildContext context) {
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
          const SizedBox(height: 10),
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
              return ColorSwatchButton(
                color: color,
                isSelected: _selected == color,
                onTap: () => _select(color),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// One colour of the picker: presses in; when chosen, ringed and ticked.
class ColorSwatchButton extends StatelessWidget {
  const ColorSwatchButton({
    super.key,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: PressableScale(
        scale: 0.85,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: _duration,
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: isSelected ? 1 : 0),
                width: 3,
              ),
            ),
            child: AnimatedScale(
              scale: isSelected ? 1 : 0,
              duration: _duration,
              curve: Curves.easeOutBack,
              child: Icon(
                Icons.check_rounded,
                color: context.palette.onAccent,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
