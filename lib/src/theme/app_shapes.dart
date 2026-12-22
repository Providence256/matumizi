// To add a token: add the field to the constructor, both modes, copyWith
// and lerp.
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Corner radii, by kind of surface: `context.shapes`.
@immutable
class AppShapes extends ThemeExtension<AppShapes> {
  const AppShapes({
    required this.card,
    required this.itemCard,
    required this.hero,
    required this.field,
    required this.pill,
    required this.badge,
  });

  static final light = const AppShapes(
    card: 20,
    itemCard: 22,
    hero: 28,
    field: 14,
    pill: 16,
    badge: 12,
  );

  static final dark = const AppShapes(
    card: 20,
    itemCard: 22,
    hero: 28,
    field: 14,
    pill: 16,
    badge: 12,
  );

  /// Cards, grouped lists, chips rows.
  final double card;

  /// Budget, goal, debt and subscription cards.
  final double itemCard;

  /// The purple hero cards.
  final double hero;

  /// Text fields and picker fields.
  final double field;

  /// Segmented controls.
  final double pill;

  /// Chips and icon badges.
  final double badge;

  @override
  AppShapes copyWith({
    double? card,
    double? itemCard,
    double? hero,
    double? field,
    double? pill,
    double? badge,
  }) {
    return AppShapes(
      card: card ?? this.card,
      itemCard: itemCard ?? this.itemCard,
      hero: hero ?? this.hero,
      field: field ?? this.field,
      pill: pill ?? this.pill,
      badge: badge ?? this.badge,
    );
  }

  @override
  AppShapes lerp(AppShapes? other, double t) {
    if (other is! AppShapes) return this;
    return AppShapes(
      card: lerpDouble(card, other.card, t)!,
      itemCard: lerpDouble(itemCard, other.itemCard, t)!,
      hero: lerpDouble(hero, other.hero, t)!,
      field: lerpDouble(field, other.field, t)!,
      pill: lerpDouble(pill, other.pill, t)!,
      badge: lerpDouble(badge, other.badge, t)!,
    );
  }
}
