import 'package:flutter/material.dart';
import 'package:matumizi/src/routing/app_layout.dart';

/// On a big iPad, draws the whole app a bit larger: the screens are made
/// for a phone, and at their phone size they look lost on 13 inches.
///
/// Placed above `MaterialApp`: screens, sheets, dialogs and toasts all grow
/// alike. On a phone, and up to an 11" iPad, it changes nothing.
class TabletScale extends StatelessWidget {
  const TabletScale({super.key, required this.child});

  final Widget child;

  /// An 11" iPad (834 points) shows the screens at their phone size; larger
  /// ones grow with the screen, up to [_maxScale].
  static const _referenceSide = 834.0;
  static const _maxScale = 1.25;

  /// How much the app is enlarged on a screen of this [size].
  static double scaleFor(Size size) =>
      (size.shortestSide / _referenceSide).clamp(1.0, _maxScale);

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final size = data.size;
    final scale = scaleFor(size);
    if (scale == 1) return child;

    return FittedBox(
      // Scales painting and taps alike.
      child: SizedBox.fromSize(
        size: size / scale,
        child: MediaQuery(
          data: data.copyWith(
            size: size / scale,
            // Images are decoded for the enlarged size: still sharp.
            devicePixelRatio: data.devicePixelRatio * scale,
            padding: data.padding / scale,
            viewPadding: data.viewPadding / scale,
            viewInsets: data.viewInsets / scale,
            systemGestureInsets: data.systemGestureInsets / scale,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// On a tablet, a screen shown over the tabs (sign-in, new transaction,
/// transaction details…) in a centred column of a large phone's width,
/// instead of stretched across the screen. On a phone it changes nothing.
class TabletColumn extends StatelessWidget {
  const TabletColumn({super.key, required this.child});

  final Widget child;

  /// A large phone's width, a bit wider.
  static const maxWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final size = data.size;
    if (size.shortestSide < AppLayout.tabletShortestSide ||
        size.width <= maxWidth) {
      return child;
    }
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: SizedBox(
          width: maxWidth,
          child: MediaQuery(
            data: data.copyWith(size: Size(maxWidth, size.height)),
            child: child,
          ),
        ),
      ),
    );
  }
}
