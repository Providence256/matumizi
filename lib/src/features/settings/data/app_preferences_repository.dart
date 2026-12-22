import 'package:matumizi/src/features/settings/domain/app_preferences.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Theme and language, stored as text in the `preferences` box.
class AppPreferencesRepository {
  AppPreferencesRepository(this._box);

  static const themeKey = 'themeMode';
  static const localeKey = 'locale';

  final Box<String> _box;

  AppPreferences load() => AppPreferences(
    themeMode:
        ThemeMode.values.asNameMap()[_box.get(themeKey)] ?? ThemeMode.system,
    locale: switch (_box.get(localeKey)) {
      final String code? when code.isNotEmpty => Locale(code),
      _ => null,
    },
  );

  Future<void> saveThemeMode(ThemeMode mode) => _box.put(themeKey, mode.name);

  /// [locale] null goes back to the device language.
  Future<void> saveLocale(Locale? locale) =>
      _box.put(localeKey, locale?.languageCode ?? '');
}

final appPreferencesRepositoryProvider = Provider<AppPreferencesRepository>(
  (ref) => AppPreferencesRepository(
    Hive.box<String>(HiveDataStore.preferencesBoxName),
  ),
);
