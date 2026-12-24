import 'package:dio/dio.dart';
import 'package:matumizi/src/features/analytics/data/performance_client.dart';

/// Times each request with [PerformanceClient]: Firebase does not see
/// Dart's requests by itself. Only the address (without its query), the
/// method, the status, the size and the type of the answer are sent.
class PerformanceInterceptor extends Interceptor {
  PerformanceInterceptor(this._performance);

  final PerformanceClient _performance;

  static const _key = 'performanceTrace';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.extra[_key] = await _performance.startHttp(
      options.uri,
      options.method,
    );
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    await _stop(response.requestOptions, response);
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    await _stop(err.requestOptions, err.response);
    handler.next(err);
  }

  Future<void> _stop(RequestOptions options, Response<dynamic>? response) {
    final trace = options.extra.remove(_key);
    if (trace is! HttpTrace) return Future.value();
    return trace.stop(
      statusCode: response?.statusCode,
      responseBytes: int.tryParse(
        response?.headers.value(Headers.contentLengthHeader) ?? '',
      ),
      contentType: response?.headers.value(Headers.contentTypeHeader),
    );
  }
}
