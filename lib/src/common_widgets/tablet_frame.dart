import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// On a tablet, shows the app's phone screens in a centred column, a bit
/// larger on big iPads, instead of stretching them across the whole width
/// (tiny controls, buttons as wide as the screen, empty space below).
///
/// Placed above `MaterialApp`: screens, sheets, dialogs and toasts all live
/// in the column. On a phone it changes nothing.
class TabletFrame extends StatelessWidget {
  const TabletFrame({super.key, required this.background, required this.child});

  /// Fills the sides of the screen, around the column.
  final Color background;
  final Widget child;

  /// From this shortest side on, the screen is a tablet's (Material's
  /// breakpoint: an unfolded foldable is one too).
  static const tabletShortestSide = 600.0;

  /// The column's width, in the app's points: a large phone's, a bit wider.
  static const maxContentWidth = 560.0;

  /// An 11" iPad (834 points) shows the screens at their phone size; larger
  /// ones grow with the screen, up to [_maxScale].
  static const _referenceSide = 834.0;
  static const _maxScale = 1.25;

  /// How much the column is enlarged on a screen of this [size].
  static double scaleFor(Size size) =>
      (size.shortestSide / _referenceSide).clamp(1.0, _maxScale);

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final size = data.size;
    if (size.shortestSide < tabletShortestSide) return child;

    final scale = scaleFor(size);
    final inner = Size(
      math.min(size.width / scale, maxContentWidth),
      size.height / scale,
    );
    return ColoredBox(
      color: background,
      child: Center(
        child: SizedBox(
          width: inner.width * scale,
          height: size.height,
          // Scales painting and taps alike.
          child: FittedBox(
            child: SizedBox.fromSize(
              size: inner,
              child: MediaQuery(
                data: data.copyWith(
                  size: inner,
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
          ),
        ),
      ),
    );
  }
}
