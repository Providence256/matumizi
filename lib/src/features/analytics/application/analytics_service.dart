import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/analytics/data/analytics_client.dart';
import 'package:matumizi/src/features/analytics/data/analytics_preferences_repository.dart';
import 'package:matumizi/src/features/analytics/data/performance_client.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';

/// The app's way to usage statistics: sends only while the user allows it
/// (Settings), never waits for the network and never fails a user's
/// action. A failed send is only logged. The same switch turns the
/// performance measures ([PerformanceClient]) on and off.
class AnalyticsService {
  AnalyticsService({
    required AnalyticsClient client,
    required AnalyticsPreferencesRepository preferences,
    required ErrorLogger logger,
    PerformanceClient performance = const NoPerformanceClient(),
  }) : _client = client,
       _performance = performance,
       _preferences = preferences,
       _logger = logger;

  final AnalyticsClient _client;
  final PerformanceClient _performance;
  final AnalyticsPreferencesRepository _preferences;
  final ErrorLogger _logger;

  bool get enabled => _preferences.enabled;

  /// At launch: applies the stored choice (collection starts off).
  Future<void> start() => _apply(enabled);

  Future<void> setEnabled(bool enabled) async {
    await _preferences.saveEnabled(enabled);
    await _apply(enabled);
  }

  Future<void> _apply(bool enabled) async {
    await _client.setCollectionEnabled(enabled);
    await _performance.setCollectionEnabled(enabled);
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
    performance: ref.watch(performanceClientProvider),
  ),
);
