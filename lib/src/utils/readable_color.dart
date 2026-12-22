import 'package:flutter/material.dart';

extension ReadableColor on Color {
  /// The colour as shown on the current background. In dark mode, the dark
  /// category and account colours (brown, navy, deep red) disappeared on the
  /// near-black background: they are lifted to a readable lightness, keeping
  /// their hue. Light mode and bright colours are unchanged.
  Color readable(BuildContext context) {
    if (Theme.of(context).brightness != Brightness.dark) return this;
    if (computeLuminance() >= 0.2) return this;
    final hsl = HSLColor.fromColor(this);
    return hsl
        .withLightness(hsl.lightness < 0.62 ? 0.62 : hsl.lightness)
        .toColor();
  }
}
