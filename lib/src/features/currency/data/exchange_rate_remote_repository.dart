import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:dio/dio.dart';
import 'package:matumizi/src/utils/dio_provider.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExchangeRateRemoteRepository {
  ExchangeRateRemoteRepository(
    this._dioClient, {
    ErrorLogger logger = const ErrorLogger(),
  }) : _logger = logger;

  final DioClient _dioClient;
  final ErrorLogger _logger;

  Future<ExchangeRates> fetchExchangeRates(String baseCurrency) async {
    final String requestPath = 'latest/$baseCurrency';
    try {
      final response = await _dioClient.get(requestPath);
      // The API answers 200 with {"result": "error"} for unknown currencies.
      if (response.statusCode == 200 && response.data['result'] == 'success') {
        return ExchangeRates.fromJson(response.data);
      } else {
        throw Exception('Failed to load exchange rates');
      }
    } on DioException catch (e, st) {
      // Offline most of the time: the cached rates are used instead.
      _logger.logError(
        e,
        st,
        message: 'Exchange rates request failed',
        expected: true,
      );
      rethrow;
    }
  }
}

final exchangeRateRemoteRepositoryProvider =
    Provider<ExchangeRateRemoteRepository>((ref) {
      final dioClient = ref.watch(dioClientProvider);
      return ExchangeRateRemoteRepository(
        dioClient,
        logger: ref.watch(errorLoggerProvider),
      );
    });
