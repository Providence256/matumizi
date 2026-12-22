import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// A chart type to pick: its icon and name, outlined and ticked when chosen.
class ChartStyleCard extends StatelessWidget {
  const ChartStyleCard({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final idle = context.palette.outlineIdle;

    return Semantics(
      button: true,
      selected: selected,
      child: PressableScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
            decoration: BoxDecoration(
              color: context.palette
                  .tint(primary, Tint.chip)
                  .withValues(alpha: selected ? null : 0),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? primary : idle,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              // The full width of the card: the icon and name centred.
              fit: StackFit.passthrough,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selected
                            ? primary
                            : primary.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color: selected ? context.palette.onAccent : primary,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: theme.textTheme.labelLarge!.copyWith(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected ? primary : null,
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: -8,
                  right: -2,
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutBack,
                    child: Icon(Iconsax.tick_circle5, size: 20, color: primary),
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
