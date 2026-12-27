import 'package:flutter/material.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// One total of the period (income or expenses): a card like the other
/// Overview cards, with a coloured badge at the top left, the name in
/// small and the amount large below it, all aligned on the left.
class OverviewTotalTile extends StatelessWidget {
  const OverviewTotalTile({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.format,
  });

  final String label;
  final IconData icon;

  /// The badge's colour: the brand's purple for income, the orange accent
  /// for expenses.
  final Color color;

  /// The amount rolls to [value], written with [format].
  final double value;
  final String Function(double value) format;

  @override
  Widget build(BuildContext context) {
    final styles = context.textStyles;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(context.shapes.itemCard),
          border: Border.all(color: context.palette.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Badge(icon: icon, color: color),
            const SizedBox(height: 14),
            Text(label, style: styles.itemMuted),
            const SizedBox(height: 4),
            // Large amounts shrink instead of overflowing the card.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedAmount(
                value: value,
                format: format,
                style: styles.itemAmount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(context.shapes.badge),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}
