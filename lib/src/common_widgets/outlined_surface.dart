import 'package:flutter/material.dart';

/// A filled surface with a rounded border, its content (and the ink of its
/// taps) clipped to the corners.
///
/// The border is painted over the clip, not inside it. Clipped with it,
/// as a bordered `Material` or `Container` with a `clipBehavior` does, the
/// border loses its outer edge in the corners on Impeller (the renderer on
/// phones), and the four corners look cut, mostly in light mode.
class OutlinedSurface extends StatelessWidget {
  const OutlinedSurface({
    super.key,
    required this.color,
    required this.radius,
    required this.side,
    required this.child,
  });

  /// A pill: fully rounded ends.
  static const pill = 999.0;

  final Color color;
  final double radius;
  final BorderSide side;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: corners,
        border: Border.fromBorderSide(side),
      ),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: corners),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
