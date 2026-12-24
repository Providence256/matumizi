import 'package:matumizi/src/features/authentication/data/session.dart';
import 'dart:convert';

import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'currency_service.g.dart';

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

/// The user's default currency: totals, budgets and new accounts use it.
/// Each user has their own.
@Riverpod(keepAlive: true, name: 'defaultCurrencyProvider')
class DefaultCurrencyController extends _$DefaultCurrencyController {
  @override
  Currency build() {
    ref.watch(sessionProvider);
    final dataStore = ref.watch(dataStoreProvider);
    // Also changed by the sync (another phone) and the restore: the
    // amounts, and the home screen widget, follow at once.
    final subscription = dataStore.watchDefaultCurrency().listen((currency) {
      if (currency != state) state = currency;
    });
    ref.onDispose(subscription.cancel);
    return dataStore.getDefaultCurrency();
  }

  void updateDefaultCurrency(Currency currency) {
    state = currency;
    ref.read(dataStoreProvider).setDefaultCurrency(currency);
  }
}
