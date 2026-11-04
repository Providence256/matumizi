import 'dart:ui';

import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';

class AppPreferences {
  const AppPreferences({this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;

  /// Null follows the device language.
  final Locale? locale;
}

/// Theme and language, stored as text in the `preferences` box.
class AppPreferencesController extends StateNotifier<AppPreferences> {
  AppPreferencesController(this._box)
    : super(
        AppPreferences(
          themeMode:
              ThemeMode.values.asNameMap()[_box.get(themeKey)] ??
              ThemeMode.system,
          locale: switch (_box.get(localeKey)) {
            final String code? when code.isNotEmpty => Locale(code),
            _ => null,
          },
        ),
      );

  static const themeKey = 'themeMode';
  static const localeKey = 'locale';

  final Box<String> _box;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AppPreferences(themeMode: mode, locale: state.locale);
    await _box.put(themeKey, mode.name);
  }

  /// [locale] null goes back to the device language.
  Future<void> setLocale(Locale? locale) async {
    state = AppPreferences(themeMode: state.themeMode, locale: locale);
    await _box.put(localeKey, locale?.languageCode ?? '');
  }
}

final appPreferencesProvider =
    StateNotifierProvider<AppPreferencesController, AppPreferences>(
      (ref) => AppPreferencesController(
        Hive.box<String>(HiveDataStore.preferencesBoxName),
      ),
    );

/// The language actually used: the chosen one, or the device's if supported
/// (English otherwise). Same rule as MaterialApp's default resolution.
Locale resolveLocale(Locale? chosen, List<Locale> deviceLocales) {
  if (chosen != null) return chosen;
  const supported = AppLocalizations.supportedLocales;
  for (final device in deviceLocales) {
    for (final locale in supported) {
      if (locale.languageCode == device.languageCode) return locale;
    }
  }
  return supported.first;
}

final appLocaleProvider = Provider<Locale>((ref) {
  final chosen = ref.watch(appPreferencesProvider.select((p) => p.locale));
  return resolveLocale(chosen, PlatformDispatcher.instance.locales);
});

/// Texts for code without a BuildContext, e.g. notifications.
final appLocalizationsProvider = Provider<AppLocalizations>(
  (ref) => lookupAppLocalizations(ref.watch(appLocaleProvider)),
);
