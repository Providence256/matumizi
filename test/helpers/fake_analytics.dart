import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/data/analytics_client.dart';
import 'package:matumizi/src/features/analytics/data/analytics_preferences_repository.dart';
import 'package:matumizi/src/features/analytics/data/performance_client.dart';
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

/// A measure [FakePerformanceClient] received: what [stop] was given.
class FakeTrace implements PerformanceTrace, HttpTrace {
  FakeTrace(this.name);

  final String name;
  bool stopped = false;
  Map<String, int> metrics = const {};
  Map<String, String> attributes = const {};
  int? statusCode;
  int? responseBytes;
  String? contentType;

  @override
  Future<void> stop({
    Map<String, int> metrics = const {},
    Map<String, String> attributes = const {},
    int? statusCode,
    int? responseBytes,
    String? contentType,
  }) async {
    stopped = true;
    this.metrics = metrics;
    this.attributes = attributes;
    this.statusCode = statusCode;
    this.responseBytes = responseBytes;
    this.contentType = contentType;
  }
}

/// Records what would be sent to Firebase Performance. A request's trace
/// is named `METHOD url`.
class FakePerformanceClient implements PerformanceClient {
  final traces = <FakeTrace>[];
  bool? collectionEnabled;

  @override
  Future<void> setCollectionEnabled(bool enabled) async =>
      collectionEnabled = enabled;

  @override
  Future<PerformanceTrace> startTrace(String name) async =>
      _add(FakeTrace(name));

  @override
  Future<HttpTrace> startHttp(Uri url, String method) async =>
      _add(FakeTrace('$method $url'));

  FakeTrace _add(FakeTrace trace) {
    traces.add(trace);
    return trace;
  }
}
