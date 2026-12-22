import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/app_menu_colors.dart';
import 'package:matumizi/src/theme/app_palette.dart';
import 'package:matumizi/src/theme/app_shapes.dart';
import 'package:matumizi/src/theme/app_spacing.dart';
import 'package:matumizi/src/theme/app_text_styles.dart';

export 'package:matumizi/src/theme/app_menu_colors.dart';
export 'package:matumizi/src/theme/app_palette.dart';
export 'package:matumizi/src/theme/app_shapes.dart';
export 'package:matumizi/src/theme/app_spacing.dart';
export 'package:matumizi/src/theme/app_text_styles.dart';

/// Short access to the theme extensions registered by `AppTheme`.
///
/// A theme without them (a bare `MaterialApp`, as in widget tests) gets the
/// light or dark defaults of its brightness.
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);

  bool get _dark => theme.brightness == Brightness.dark;

  AppPalette get palette =>
      theme.extension<AppPalette>() ??
      (_dark ? AppPalette.dark : AppPalette.light);

  AppShapes get shapes => theme.extension<AppShapes>() ?? AppShapes.light;

  AppSpacing get spacing => theme.extension<AppSpacing>() ?? AppSpacing.light;

  AppTextStyles get textStyles =>
      theme.extension<AppTextStyles>() ??
      AppTextStyles.from(theme.textTheme, palette);

  AppMenuColors get menuIcons =>
      theme.extension<AppMenuColors>() ?? AppMenuColors.light;
}
