import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter/material.dart';

/// The big card at the top of a screen (total balance, accounts, debts,
/// subscriptions): the brand purple with soft translucent circles for depth,
/// flat (no shadow). Gives each screen its "shape" around its key number.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// The brand purple; a deeper one in dark mode, where the bright purple
  /// glared on the near-black page.
  static Color colorOf(BuildContext context) => context.palette.heroBackground;

  @override
  Widget build(BuildContext context) {
    // Fainter circles in dark mode: on the deeper purple they stood out.
    final bubble = context.palette.heroBubbleAlpha;

    return ClipRRect(
      borderRadius: BorderRadius.circular(context.shapes.hero),
      child: Material(
        color: colorOf(context),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Decorative shapes, cut by the rounded corners.
              Positioned(
                top: -60,
                right: -40,
                child: _Bubble(size: 180, alpha: bubble),
              ),
              Positioned(
                top: 80,
                right: -60,
                child: _Bubble(size: 150, alpha: bubble),
              ),
              Positioned(
                bottom: -50,
                left: -30,
                child: _Bubble(size: 130, alpha: bubble * 0.65),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.palette.onAccent.withValues(alpha: alpha),
      ),
    );
  }
}
