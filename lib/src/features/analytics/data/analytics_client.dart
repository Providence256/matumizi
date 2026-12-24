import 'dart:developer';

import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';

/// Where the usage statistics go: Google Analytics in the app, the
/// developer log otherwise (debug builds, demo mode, tests).
abstract class AnalyticsClient {
  /// Turns sending on or off, for the next launches too.
  Future<void> setCollectionEnabled(bool enabled);

  Future<void> logEvent(AnalyticsEvent event);

  /// [screen]: the route's pattern (`/home/transaction/:id`), never an id.
  Future<void> logScreen(String screen);

  /// [value] null clears it.
  Future<void> setUserProperty(AnalyticsUserProperty property, String? value);
}

/// Sends nothing: writes each event to the developer log.
class LoggerAnalyticsClient implements AnalyticsClient {
  const LoggerAnalyticsClient();

  static void _log(String message) => log(message, name: 'Analytics');

  @override
  Future<void> setCollectionEnabled(bool enabled) async =>
      _log('collection ${enabled ? 'on' : 'off'}');

  @override
  Future<void> logEvent(AnalyticsEvent event) async => _log('$event');

  @override
  Future<void> logScreen(String screen) async => _log('screen $screen');

  @override
  Future<void> setUserProperty(
    AnalyticsUserProperty property,
    String? value,
  ) async => _log('${property.key} = $value');
}
