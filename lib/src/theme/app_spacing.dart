// To add a token: add the field to the constructor, both modes, copyWith
// and lerp.
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// The spacing scale: `context.spacing`.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.screen,
  });

  static final light = const AppSpacing(
    xs: 4,
    sm: 8,
    md: 12,
    lg: 20,
    xl: 24,
    screen: 24,
  );

  static final dark = const AppSpacing(
    xs: 4,
    sm: 8,
    md: 12,
    lg: 20,
    xl: 24,
    screen: 24,
  );

  final double xs;

  final double sm;

  final double md;

  final double lg;

  final double xl;

  /// Padding around a screen's content.
  final double screen;

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? screen,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      screen: screen ?? this.screen,
    );
  }

  @override
  AppSpacing lerp(AppSpacing? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      screen: lerpDouble(screen, other.screen, t)!,
    );
  }
}
