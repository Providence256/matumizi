import 'package:clock/clock.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ExchangeRateLocalRepository {
  ExchangeRateLocalRepository(this._box);
  final Box<ExchangeRates> _box;

  ExchangeRates? getCachedRates() {
    return _box.get('exchange_rates');
  }

  Future<void> saveRates(ExchangeRates rates) async {
    await _box.put('exchange_rates', rates);
  }

  bool isCacheValid(ExchangeRates rates) {
    final now = clock.now().millisecondsSinceEpoch ~/ 1000;

    return now < rates.nextUpdateUnix;
  }
}

final exchangeRateLocalRepositoryProvider =
    Provider<ExchangeRateLocalRepository>((ref) {
      final box = Hive.box<ExchangeRates>(HiveDataStore.exchangeRateBoxName);

      return ExchangeRateLocalRepository(box);
    });
