import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// The card of a budget, goal, debt or subscription: same shell as the
/// Home cards (white with a soft shadow, a raised surface in dark mode), a
/// tinted badge, a title and a muted subtitle, then [children].
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.badge,
    required this.color,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.trailing,
    this.children = const [],
    this.onTap,
    this.highlighted = false,
    this.highlightColor,
  });

  /// Icon, picture or initials, drawn in [color] on a soft tint of it.
  final Widget badge;
  final Color color;
  final String title;
  final String? subtitle;

  /// Overrides the muted colour (e.g. red when overdue).
  final Color? subtitleColor;
  final Widget? trailing;
  final List<Widget> children;
  final VoidCallback? onTap;

  /// Outlined in [highlightColor] (else [color]): due soon, overdue.
  final bool highlighted;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = context.shapes.itemCard;

    return PressableScale(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: palette.cardShadow,
        ),
        child: OutlinedSurface(
          color: palette.card,
          radius: radius,
          side: highlighted
              ? BorderSide(color: highlightColor ?? color, width: 1.5)
              : BorderSide(color: palette.cardBorder),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.badgeTint(color),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(color: color, size: 22),
                          child: DefaultTextStyle.merge(
                            style: context.textStyles.badgeLabel.copyWith(
                              color: color,
                            ),
                            child: badge,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.itemTitle,
                            ),
                            if (subtitle != null)
                              WordSafeText(
                                subtitle!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.itemMuted.copyWith(
                                  color: subtitleColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "1 240,00 €  sur 2 000,00 €": the amount, then the total in grey.
class ItemAmount extends StatelessWidget {
  const ItemAmount({super.key, required this.amount, this.of, this.color});

  final String amount;
  final String? of;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          amount,
          style: context.textStyles.itemAmount.copyWith(color: color),
        ),
        if (of != null) Text(of!, style: context.textStyles.itemAmountTotal),
      ],
    );
  }
}

/// A rounded bar filling up to [value] (0..1) on a soft track; [marker]
/// (0..1) draws a tick, e.g. where spending "should" be by now.
class ItemProgressBar extends StatelessWidget {
  const ItemProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.marker,
  });

  final double value;
  final Color color;
  final double? marker;

  static const _height = 8.0;

  @override
  Widget build(BuildContext context) {
    final track = context.palette.track;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: 14,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              AnimatedProgressBar(
                value: value.clamp(0.0, 1.0),
                minHeight: _height,
                radius: _height / 2,
                color: color,
                backgroundColor: track,
              ),
              if (marker != null)
                Positioned(
                  left: (width * marker! - 1).clamp(0.0, width - 2),
                  child: Container(
                    width: 2,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A small rounded label in [color], e.g. "Ce mois-ci" or "27 %".
class ItemPill extends StatelessWidget {
  const ItemPill({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium!.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
