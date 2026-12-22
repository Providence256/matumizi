import 'package:matumizi/src/features/settings/data/app_preferences_repository.dart';
import 'package:matumizi/src/features/settings/data/launch_theme_repository.dart';
import 'package:matumizi/src/features/settings/domain/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_preferences_controller.g.dart';

/// The theme and language in use, read by the whole app.
@Riverpod(keepAlive: true, name: 'appPreferencesProvider')
class AppPreferencesController extends _$AppPreferencesController {
  @override
  AppPreferences build() => ref.watch(appPreferencesRepositoryProvider).load();

  AppPreferencesRepository get _repository =>
      ref.read(appPreferencesRepositoryProvider);

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AppPreferences(themeMode: mode, locale: state.locale);
    await _repository.saveThemeMode(mode);
    // The next launch screen follows it too.
    await ref.read(launchThemeRepositoryProvider).apply(mode);
  }

  /// [locale] null goes back to the device language.
  Future<void> setLocale(Locale? locale) async {
    state = AppPreferences(themeMode: state.themeMode, locale: locale);
    await _repository.saveLocale(locale);
  }
}
