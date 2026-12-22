import 'dart:ui';

import 'package:matumizi/src/features/settings/application/app_preferences_controller.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
