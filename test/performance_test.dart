import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/utils/performance_interceptor.dart';
import 'package:matumizi/src/utils/startup_timer.dart';

import 'helpers/fake_analytics.dart';

/// Answers every request with [status], without the network.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status);

  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{"result":"success"}',
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
      Headers.contentLengthHeader: ['20'],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  Dio dio(FakePerformanceClient performance, int status) =>
      Dio(BaseOptions(baseUrl: 'https://open.er-api.com/v6/'))
        ..httpClientAdapter = _FakeAdapter(status)
        ..interceptors.add(PerformanceInterceptor(performance));

  test('a request is timed with its status, size and type', () async {
    final performance = FakePerformanceClient();

    await dio(performance, 200).get<String>('latest/USD');

    final trace = performance.traces.single;
    expect(trace.name, 'GET https://open.er-api.com/v6/latest/USD');
    expect(trace.stopped, isTrue);
    expect(trace.statusCode, 200);
    expect(trace.responseBytes, 20);
    expect(trace.contentType, 'application/json');
  });

  test('a failed request is timed too', () async {
    final performance = FakePerformanceClient();

    await expectLater(
      dio(performance, 500).get<String>('latest/USD'),
      throwsA(isA<DioException>()),
    );

    expect(performance.traces.single.statusCode, 500);
    expect(performance.traces.single.stopped, isTrue);
  });

  test('start-up steps become snake case metrics in ms', () async {
    startupSteps.clear();
    await timeStartupStep('App Check', () async {});
    await timeStartupStep('Hive', () async {});

    expect(startupMetrics().keys, ['app_check_ms', 'hive_ms']);
    expect(startupMetrics().values, everyElement(greaterThanOrEqualTo(0)));
  });
}
