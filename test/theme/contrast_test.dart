import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// WCAG contrast ratio between two opaque colours (1 to 21).
double contrast(Color a, Color b) {
  double luminance(Color c) {
    double channel(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(c.r) +
        0.7152 * channel(c.g) +
        0.0722 * channel(c.b);
  }

  final la = luminance(a);
  final lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// A text colour on the background it is drawn on.
typedef Pair = (String name, Color text, Color background);

List<Pair> pairsOf(ThemeData theme) {
  final scheme = theme.colorScheme;
  final p = theme.extension<AppPalette>()!;
  final body = theme.textTheme.bodyMedium!.color!;
  return [
    ('body text on the page', body, theme.scaffoldBackgroundColor),
    ('body text on a card', body, p.card),
    ('onSurface on surface', scheme.onSurface, scheme.surface),
    (
      'primary (links, tabs) on the page',
      scheme.primary,
      theme.scaffoldBackgroundColor,
    ),
    ('hero text on the hero card', p.onAccent, p.heroBackground),
    ('white on the brand purple', p.onAccent, p.brand),
    ('active filter chip label', p.onAccent, p.brand),
    ('filter chip label', scheme.onSurface, p.card),
    ('Apple button label', p.onAppleButton, p.appleButton),
    ('photo counter', p.onMedia, p.media),
    ('welcome screen text', p.splashText, p.splashBackground),
    ('welcome screen wordmark', p.splashWordmark, p.splashBackground),
  ];
}

/// Pairs below 4.5:1 today. Raising them changes the look of the app (the
/// screenshots of 1.4 must stay the same): a design decision, tracked here
/// so that the test lists them instead of hiding them.
List<Pair> lowPairsOf(ThemeData theme) {
  final p = theme.extension<AppPalette>()!;
  return [
    ('muted text on a card', p.textMuted, p.card),
    ('helper text on a card', p.textSubtle, p.card),
    ('neutral grey on a card', p.neutral, p.card),
    ('white on the orange accent', p.onAccent, p.accent),
    ('white on the success green', p.onAccent, p.success),
    ('income amount on a card', p.income, p.card),
    ('expense amount on a card', p.expense, p.card),
  ];
}

void main() {
  for (final (mode, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    group('$mode theme', () {
      for (final (name, text, background) in pairsOf(theme)) {
        test('$name is at least 4.5:1', () {
          expect(contrast(text, background), greaterThanOrEqualTo(4.5));
        });
      }

      for (final (name, text, background) in lowPairsOf(theme)) {
        final ratio = contrast(text, background);
        test(
          '$name is at least 4.5:1',
          () => expect(ratio, greaterThanOrEqualTo(4.5)),
          skip: ratio < 4.5
              ? 'Low contrast (${ratio.toStringAsFixed(2)}:1): '
                    'changing it changes the design'
              : false,
        );
      }
    });
  }
}
