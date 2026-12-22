import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:matumizi/src/features/settings/presentation/widgets/theme_preview.dart';

/// A theme to pick: a small preview of the app in it, its icon and name;
/// outlined, ticked and slightly raised when chosen.
class ThemeCard extends StatelessWidget {
  const ThemeCard({
    super.key,
    required this.mode,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final palette = context.palette;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: PressableScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: _duration,
            curve: Curves.easeOut,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: selected ? palette.selectedTint(primary) : null,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? primary : palette.outlineIdle,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              spacing: 8,
              children: [
                Stack(
                  children: [
                    // A fixed height: on a tablet, wide cards stay short.
                    SizedBox(
                      height: 128,
                      width: double.infinity,
                      child: ThemePreview(mode: mode),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: AnimatedScale(
                        scale: selected ? 1 : 0,
                        duration: _duration,
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: palette.onAccent,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: palette.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Icon above the name: a name on two lines ("Selon le
                // système") keeps it centred.
                Icon(
                  icon,
                  size: 18,
                  color: selected ? primary : palette.textSubtle,
                ),
                AnimatedDefaultTextStyle(
                  duration: _duration,
                  style: context.textStyles.optionLabel.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? primary : null,
                  ),
                  child: Text(label, textAlign: TextAlign.center),
                ),
                const SizedBox(height: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
