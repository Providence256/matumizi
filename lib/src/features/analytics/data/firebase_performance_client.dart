import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:matumizi/src/features/analytics/data/performance_client.dart';

/// [PerformanceClient] sending to Firebase Performance Monitoring.
///
/// Off in debug builds, like the statistics (`--dart-define=ANALYTICS_DEBUG
/// =true` to check the measures in the console). Collection starts off in
/// the manifest and Info.plist; the choice set here is kept by Firebase for
/// the next launches, so the start-up of the next launch is measured only
/// if the user allows it.
class FirebasePerformanceClient implements PerformanceClient {
  FirebasePerformanceClient(this._performance);

  final FirebasePerformance _performance;

  static const _sends = !kDebugMode || bool.fromEnvironment('ANALYTICS_DEBUG');

  @override
  Future<void> setCollectionEnabled(bool enabled) =>
      _performance.setPerformanceCollectionEnabled(enabled && _sends);

  @override
  Future<PerformanceTrace> startTrace(String name) async {
    if (!_sends) return const NoPerformanceClient().startTrace(name);
    final trace = _performance.newTrace(name);
    await trace.start();
    return _FirebaseTrace(trace);
  }

  @override
  Future<HttpTrace> startHttp(Uri url, String method) async {
    if (!_sends) return const NoPerformanceClient().startHttp(url, method);
    final metric = _performance.newHttpMetric(
      // Without the query: only the address' pattern is measured.
      '${url.origin}${url.path}',
      _methods[method.toUpperCase()] ?? HttpMethod.Get,
    );
    await metric.start();
    return _FirebaseHttpTrace(metric);
  }

  static const _methods = {
    'GET': HttpMethod.Get,
    'POST': HttpMethod.Post,
    'PUT': HttpMethod.Put,
    'DELETE': HttpMethod.Delete,
    'PATCH': HttpMethod.Patch,
    'HEAD': HttpMethod.Head,
    'OPTIONS': HttpMethod.Options,
  };
}

class _FirebaseTrace implements PerformanceTrace {
  _FirebaseTrace(this._trace);

  final Trace _trace;

  @override
  Future<void> stop({
    Map<String, int> metrics = const {},
    Map<String, String> attributes = const {},
  }) async {
    metrics.forEach(_trace.setMetric);
    attributes.forEach(_trace.putAttribute);
    await _trace.stop();
  }
}

class _FirebaseHttpTrace implements HttpTrace {
  _FirebaseHttpTrace(this._metric);

  final HttpMetric _metric;

  @override
  Future<void> stop({
    int? statusCode,
    int? responseBytes,
    String? contentType,
  }) async {
    _metric
      ..httpResponseCode = statusCode
      ..responsePayloadSize = responseBytes
      ..responseContentType = contentType;
    await _metric.stop();
  }
}
