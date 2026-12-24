import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the performance measures go: Firebase Performance Monitoring in
/// the app, nowhere otherwise (debug builds, demo mode, tests). Follows the
/// "usage statistics" switch, like [AnalyticsClient].
abstract class PerformanceClient {
  /// Turns sending on or off, for the next launches too.
  Future<void> setCollectionEnabled(bool enabled);

  /// Starts timing [name] (snake case); [PerformanceTrace.stop] sends it.
  Future<PerformanceTrace> startTrace(String name);

  /// Starts timing a request to [url]; [HttpTrace.stop] sends it.
  Future<HttpTrace> startHttp(Uri url, String method);
}

/// A measure being timed. Names: snake case, no leading underscore.
abstract class PerformanceTrace {
  /// [metrics]: counts or durations in milliseconds. [attributes]: kinds
  /// (`yes`, `no`...), never personal data.
  Future<void> stop({
    Map<String, int> metrics = const {},
    Map<String, String> attributes = const {},
  });
}

/// A request being timed. Nothing of the request's content is sent.
abstract class HttpTrace {
  Future<void> stop({int? statusCode, int? responseBytes, String? contentType});
}

/// Measures nothing.
class NoPerformanceClient implements PerformanceClient {
  const NoPerformanceClient();

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<PerformanceTrace> startTrace(String name) async => const _NoTrace();

  @override
  Future<HttpTrace> startHttp(Uri url, String method) async => const _NoTrace();
}

class _NoTrace implements PerformanceTrace, HttpTrace {
  const _NoTrace();

  @override
  Future<void> stop({
    Map<String, int> metrics = const {},
    Map<String, String> attributes = const {},
    int? statusCode,
    int? responseBytes,
    String? contentType,
  }) async {}
}

/// Nothing by default (tests, demo mode); Firebase in the app
/// (app_bootstrap_firebase.dart).
final performanceClientProvider = Provider<PerformanceClient>(
  (ref) => const NoPerformanceClient(),
);
