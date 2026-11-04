import 'package:dio/dio.dart';
import 'package:expense_tracker/core/network/dio_client.dart';
import 'package:expense_tracker/models/exchange_rates.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExchangeRateRemoteRepository {
  ExchangeRateRemoteRepository(this._dioClient);

  final DioClient _dioClient;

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
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Dio error: $e');
      }
      rethrow;
    }
  }
}

final exchangeRateRemoteRepositoryProvider =
    Provider<ExchangeRateRemoteRepository>((ref) {
      final dioClient = ref.watch(dioClientProvider);
      return ExchangeRateRemoteRepository(dioClient);
    });
