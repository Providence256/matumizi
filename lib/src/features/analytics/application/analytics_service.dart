import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/analytics/data/analytics_client.dart';
import 'package:matumizi/src/features/analytics/data/analytics_preferences_repository.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';

/// The app's way to usage statistics: sends only while the user allows it
/// (Settings), never waits for the network and never fails a user's
/// action. A failed send is only logged.
class AnalyticsService {
  AnalyticsService({
    required AnalyticsClient client,
    required AnalyticsPreferencesRepository preferences,
    required ErrorLogger logger,
  }) : _client = client,
       _preferences = preferences,
       _logger = logger;

  final AnalyticsClient _client;
  final AnalyticsPreferencesRepository _preferences;
  final ErrorLogger _logger;

  bool get enabled => _preferences.enabled;

  /// At launch: applies the stored choice (collection starts off).
  Future<void> start() => _client.setCollectionEnabled(enabled);

  Future<void> setEnabled(bool enabled) async {
    await _preferences.saveEnabled(enabled);
    await _client.setCollectionEnabled(enabled);
  }

  void track(AnalyticsEvent event) =>
      _send(() => _client.logEvent(event), event.name);

  void screen(String screen) =>
      _send(() => _client.logScreen(screen), 'screen');

  void userProperty(AnalyticsUserProperty property, String? value) =>
      _send(() => _client.setUserProperty(property, value), property.key);

  void _send(Future<void> Function() send, String what) {
    if (!enabled) return;
    unawaited(
      Future.sync(send).catchError(
        (Object e, StackTrace st) =>
            _logger.logError(e, st, message: 'Analytics: $what'),
      ),
    );
  }
}

/// The developer log by default (tests, demo mode); Google Analytics in
/// the app (app_bootstrap_firebase.dart).
final analyticsClientProvider = Provider<AnalyticsClient>(
  (ref) => const LoggerAnalyticsClient(),
);

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(
    client: ref.watch(analyticsClientProvider),
    preferences: ref.watch(analyticsPreferencesRepositoryProvider),
    logger: ref.watch(errorLoggerProvider),
  ),
);
