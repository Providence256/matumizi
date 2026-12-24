import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/data/analytics_client.dart';
import 'package:matumizi/src/features/analytics/data/analytics_preferences_repository.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';

/// Records what would be sent to Google Analytics.
class FakeAnalyticsClient implements AnalyticsClient {
  final events = <AnalyticsEvent>[];
  final screens = <String>[];
  final properties = <AnalyticsUserProperty, String?>{};
  bool? collectionEnabled;

  @override
  Future<void> setCollectionEnabled(bool enabled) async =>
      collectionEnabled = enabled;

  @override
  Future<void> logEvent(AnalyticsEvent event) async => events.add(event);

  @override
  Future<void> logScreen(String screen) async => screens.add(screen);

  @override
  Future<void> setUserProperty(
    AnalyticsUserProperty property,
    String? value,
  ) async => properties[property] = value;
}

/// An [AnalyticsService] sending to [client], the switch on (no stored
/// choice).
AnalyticsService fakeAnalytics(FakeAnalyticsClient client) => AnalyticsService(
  client: client,
  preferences: AnalyticsPreferencesRepository(null),
  logger: const ErrorLogger(),
);
