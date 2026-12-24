import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:matumizi/src/features/analytics/data/analytics_client.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';

/// [AnalyticsClient] sending to Google Analytics for Firebase.
///
/// Off in debug builds (events go to the developer log instead): a
/// developer's tries aren't users. Except in a build made to check the
/// events in Firebase's DebugView (`--dart-define=ANALYTICS_DEBUG=true`).
/// Collection starts off in the manifest and Info.plist, and is turned on
/// here: nothing is sent before the user's choice is read.
class FirebaseAnalyticsClient implements AnalyticsClient {
  FirebaseAnalyticsClient(this._analytics);

  final FirebaseAnalytics _analytics;

  static const _sends = !kDebugMode || bool.fromEnvironment('ANALYTICS_DEBUG');

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    await _analytics.setAnalyticsCollectionEnabled(enabled && _sends);
    if (!_sends) await _debug.setCollectionEnabled(enabled);
  }

  @override
  Future<void> logEvent(AnalyticsEvent event) => _sends
      ? _analytics.logEvent(name: event.name, parameters: event.parameters)
      : _debug.logEvent(event);

  @override
  Future<void> logScreen(String screen) => _sends
      ? _analytics.logScreenView(screenName: screen)
      : _debug.logScreen(screen);

  @override
  Future<void> setUserProperty(AnalyticsUserProperty property, String? value) =>
      _sends
      ? _analytics.setUserProperty(name: property.key, value: value)
      : _debug.setUserProperty(property, value);

  static const _debug = LoggerAnalyticsClient();
}
