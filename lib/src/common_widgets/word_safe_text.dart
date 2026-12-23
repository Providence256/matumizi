import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A [Text] that never cuts a word in two.
///
/// Flutter has no hyphenation: a word wider than its column is broken
/// anywhere ("Sombr|e"), which happens in narrow places once the phone's
/// text size is large. Here, when the longest word doesn't fit, the text is
/// made just small enough for it to fit; otherwise it is a plain [Text]
/// that follows the phone's text size.
class WordSafeText extends StatelessWidget {
  const WordSafeText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context);
        final factor = constraints.maxWidth.isFinite
            ? fitFactor(
                data,
                style: DefaultTextStyle.of(context).style.merge(style),
                textScaler: scaler,
                textDirection: Directionality.of(context),
                maxWidth: constraints.maxWidth,
              )
            : 1.0;
        return Text(
          data,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          textScaler: factor < 1 ? _Shrunk(scaler, factor) : scaler,
        );
      },
    );
  }

  /// 1 when every word of [text] fits in [maxWidth]; otherwise how much to
  /// shrink so that the longest one does.
  static double fitFactor(
    String text, {
    required TextStyle style,
    required TextScaler textScaler,
    required TextDirection textDirection,
    required double maxWidth,
  }) {
    var longest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textScaler: textScaler,
        textDirection: textDirection,
        maxLines: 1,
      )..layout();
      longest = math.max(longest, painter.width);
      painter.dispose();
    }
    // A hair of margin: rounding must not bring the cut back.
    return longest <= maxWidth ? 1 : (maxWidth / longest) * 0.98;
  }
}

/// The phone's text size, times [factor].
class _Shrunk extends TextScaler {
  const _Shrunk(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  // ignore: deprecated_member_use
  @override
  double get textScaleFactor => base.scale(1) * factor;

  @override
  bool operator ==(Object other) =>
      other is _Shrunk && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}
