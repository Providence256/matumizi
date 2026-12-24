import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/settings/application/app_preferences_controller.dart';

/// Keeps the user properties (language, theme, currency, lock) up to date,
/// from launch on.
void watchAnalyticsUserProperties(ProviderContainer container) {
  AnalyticsService analytics() => container.read(analyticsServiceProvider);

  container
    ..listen(
      appLocalizationsProvider.select((l10n) => l10n.localeName),
      (_, language) =>
          analytics().userProperty(AnalyticsUserProperty.language, language),
      fireImmediately: true,
    )
    ..listen(
      appPreferencesProvider.select((p) => p.themeMode.name),
      (_, theme) =>
          analytics().userProperty(AnalyticsUserProperty.theme, theme),
      fireImmediately: true,
    )
    ..listen(
      defaultCurrencyProvider.select((c) => c.code),
      (_, code) =>
          analytics().userProperty(AnalyticsUserProperty.defaultCurrency, code),
      fireImmediately: true,
    )
    ..listen(
      appLockProvider.select(
        (lock) => !lock.enabled
            ? 'off'
            : lock.biometrics
            ? 'biometrics'
            : 'pin',
      ),
      (_, lock) =>
          analytics().userProperty(AnalyticsUserProperty.appLock, lock),
      fireImmediately: true,
    );
}
