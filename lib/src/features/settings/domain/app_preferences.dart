import 'package:flutter/material.dart';

/// Theme and language chosen in Settings > Appearance.
class AppPreferences {
  const AppPreferences({this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;

  /// Null follows the device language.
  final Locale? locale;
}
