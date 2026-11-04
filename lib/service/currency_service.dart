import 'package:expense_tracker/persistence/session.dart';
import 'dart:convert';

import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class CurrencyService {
  static Future<List<Currency>> loadCurrencies() async {
    final jsonString = await rootBundle.loadString('assets/currencies.json');
    final List<dynamic> list = json.decode(jsonString);

    return list.map((e) => Currency.fromMap(e)).toList();
  }
}

final currenciesProvider = FutureProvider<List<Currency>>((ref) async {
  return CurrencyService.loadCurrencies();
});

final selectedCurrencyProvider = StateProvider.autoDispose<Currency>((ref) {
  final defaultCurrency = ref.watch(defaultCurrencyProvider);
  return defaultCurrency;
});

final currentCurrencyProvider = Provider<Currency?>((ref) {
  final allCurenciesAsync = ref.watch(currenciesProvider);
  final selectedCurrency = ref.watch(selectedCurrencyProvider);

  return allCurenciesAsync.when(
    data: (currencies) {
      return currencies.firstWhere(
        (currency) => currency == selectedCurrency,
        orElse: () => currencies.firstWhere((c) => c.code == 'USD'),
      );
    },
    error: (e, st) => null,
    loading: () => null,
  );
});

class DefaultCurrencyNotifier extends StateNotifier<Currency> {
  DefaultCurrencyNotifier(this.dataStorage)
    : super(dataStorage.getDefaultCurrency());

  final HiveDataStore dataStorage;

  void updateDefaultCurrency(Currency currency) {
    state = currency;
    dataStorage.setDefaultCurrency(currency);
  }
}

final defaultCurrencyProvider =
    StateNotifierProvider<DefaultCurrencyNotifier, Currency>((ref) {
      // Each user has their own default currency.
      ref.watch(sessionProvider);
      final dataStorage = ref.watch(dataStoreProvider);
      return DefaultCurrencyNotifier(dataStorage);
    });
