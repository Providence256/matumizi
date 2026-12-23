import 'package:matumizi/src/features/currency/data/exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';

/// [ExchangeRateRemoteRepository] with fixed rates, without network: for
/// the demo mode (the same amounts in every capture).
class FakeExchangeRateRemoteRepository implements ExchangeRateRemoteRepository {
  FakeExchangeRateRemoteRepository({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  /// Units of each currency for one US dollar (December 2026, rounded).
  static const perDollar = {
    'USD': 1.0,
    'CDF': 2850.0,
    'EUR': 0.92,
    'KES': 129.0,
    'RWF': 1420.0,
    'TZS': 2600.0,
    'UGX': 3700.0,
    'XAF': 605.0,
    'ZAR': 18.2,
    'GBP': 0.79,
  };

  @override
  Future<ExchangeRates> fetchExchangeRates(String baseCurrency) async {
    final base = perDollar[baseCurrency] ?? 1.0;
    final now = _now();
    return ExchangeRates(
      base: baseCurrency,
      rates: {
        for (final MapEntry(:key, :value) in perDollar.entries)
          key: value / base,
      },
      // Valid for a day: never shown as out of date.
      nextUpdateUnix:
          now.add(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000,
      lastUpdateUnix: now.millisecondsSinceEpoch ~/ 1000,
    );
  }
}
