import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/analytics/data/performance_client.dart';
import 'package:matumizi/src/utils/performance_interceptor.dart';

class DioClient {
  late final Dio _dio;

  // Free, keyless endpoint of ExchangeRate-API (rates refreshed daily).
  // Their terms require an attribution, shown in the Settings screen.
  static final String exchangeRateUrl = 'https://open.er-api.com/v6/';

  DioClient({PerformanceClient performance = const NoPerformanceClient()}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: exchangeRateUrl,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();

        return client;
      },
    );

    // Response times, for Firebase Performance (nothing in debug builds).
    _dio.interceptors.add(PerformanceInterceptor(performance));

    // Logs only in debug builds, to the developer log. The response body
    // (~160 rates) is left out: it floods the console without helping.
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          logPrint: (message) => log(message.toString(), name: 'matumizi.http'),
        ),
      );
    }
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.get(path, queryParameters: queryParameters);
  }
}

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(performance: ref.watch(performanceClientProvider));
});
