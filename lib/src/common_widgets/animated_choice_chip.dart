import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// A choice among a few, as wide as its label (they wrap to a new line):
/// filled with the brand colour and ticked when [selected], the tick
/// sliding in; presses in like a button. Flat: no shadow.
class AnimatedChoiceChip extends StatelessWidget {
  const AnimatedChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Always shown before the label (e.g. a calendar on a date chip).
  final IconData? icon;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final palette = context.palette;
    final foreground = selected
        ? palette.onAccent
        : theme.colorScheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      child: PressableScale(
        scale: 0.94,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: _duration,
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? primary : palette.control,
              borderRadius: BorderRadius.circular(context.shapes.badge),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The tick slides in, pushing the label aside.
                AnimatedSize(
                  duration: _duration,
                  curve: Curves.easeOutBack,
                  child: selected && icon == null
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: palette.onAccent,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (icon != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: Icon(icon, size: 16, color: foreground),
                  ),
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: _duration,
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    child: Text(label),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [AnimatedChoiceChip]s side by side, wrapping to a new line.
class AnimatedChoiceChips extends StatelessWidget {
  const AnimatedChoiceChips({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: children);
  }
}
