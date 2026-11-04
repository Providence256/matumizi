import 'package:expense_tracker/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Gradient colours of the [HeroCard]s, one per kind of screen.
abstract final class HeroColors {
  /// Home: the brand purple melting into orange.
  static const brand = [AppColors.primaryColor, AppColors.primaryColor];

  /// Accounts: purple into deep indigo.
  static const accounts = [Color(0xFF8635F2), Color(0xFF3D2C8D)];

  /// Subscriptions and bills: pink into purple.
  static const subscriptions = [Color(0xFFE5427A), Color(0xFF8635F2)];

  /// Money coming back (debts owed to the user).
  static const income = [Color(0xFF1FA463), Color(0xFF0E7C86)];

  /// Money to pay back.
  static const expense = [Color(0xFFFF6B39), Color(0xFFE5427A)];
}

/// The big card at the top of a screen: a gradient, soft translucent
/// circles for depth, a faint [icon] in the corner and a shadow of its own
/// colour. Gives each screen its "shape" around its key number.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.colors = HeroColors.brand,
    this.icon,
    this.padding = const EdgeInsets.all(22),
    this.onTap,
  });

  final Widget child;
  final List<Color> colors;

  /// Watermark in the bottom-right corner.
  final IconData? icon;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  static const radius = 28.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                // The brand purple, not the theme's: in dark mode the theme
                // primary is lighter (for links) and washed the card out.
                colors: const [AppColors.primaryColor, AppColors.primaryColor],
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  // Decorative shapes, cut by the rounded corners.
                  const Positioned(
                    top: -60,
                    right: -40,
                    child: _Bubble(size: 180, alpha: 0.12),
                  ),
                  const Positioned(
                    top: 80,
                    right: -60,
                    child: _Bubble(size: 150, alpha: 0.12),
                  ),
                  const Positioned(
                    bottom: -50,
                    left: -30,
                    child: _Bubble(size: 130, alpha: 0.08),
                  ),

                  Padding(padding: padding, child: child),
                ],
              ),
            ),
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
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}

/// White text styles for the content of a [HeroCard].
extension HeroText on TextTheme {
  TextStyle get heroLabel => titleMedium!.copyWith(
    color: Colors.white.withValues(alpha: 0.85),
    fontWeight: FontWeight.w500,
  );

  TextStyle get heroAmount =>
      headlineLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.w700);

  TextStyle get heroCaption =>
      titleSmall!.copyWith(color: Colors.white.withValues(alpha: 0.85));
}
