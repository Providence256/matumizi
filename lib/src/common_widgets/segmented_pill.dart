import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Options side by side in a pill ("1 mois | 3 mois | …"): a raised thumb
/// slides under the selected one. [selected] null: no thumb (e.g. a custom
/// value picked elsewhere).
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final List<T> values;
  final T? selected;
  final String Function(T value) label;
  final ValueChanged<T> onChanged;

  static const _duration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final index = selected == null ? -1 : values.indexOf(selected as T);
    final count = values.length;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        // Translucent in dark mode: visible on the page and in a sheet.
        color: palette.control,
        borderRadius: BorderRadius.circular(context.shapes.pill),
      ),
      child: Stack(
        children: [
          // The thumb: slides to the selected option, fades out without one.
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: index < 0 ? 0 : 1,
              duration: const Duration(milliseconds: 200),
              child: AnimatedAlign(
                duration: _duration,
                curve: Curves.easeOutCubic,
                alignment: Alignment(
                  count == 1
                      ? 0
                      : -1 + 2 * (index < 0 ? 0 : index) / (count - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.controlThumb,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: palette.controlThumbShadow,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final value in values)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: value == selected,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(value),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 4,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: _duration,
                            curve: Curves.easeOut,
                            style: theme.textTheme.labelLarge!.copyWith(
                              fontWeight: value == selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: value == selected
                                  ? theme.colorScheme.primary
                                  : palette.neutral,
                            ),
                            child: Text(label(value), maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
