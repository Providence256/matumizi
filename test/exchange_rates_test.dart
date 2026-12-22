import 'package:matumizi/src/utils/convert_currency_helper.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Shape of https://open.er-api.com/v6/latest/USD (trimmed).
  final json = <String, dynamic>{
    'result': 'success',
    'time_next_update_unix': 1792541902,
    'base_code': 'USD',
    'rates': {'USD': 1, 'EUR': 0.86, 'XOF': 564.12},
  };

  test('parses the open.er-api.com response', () {
    final rates = ExchangeRates.fromJson(json);

    expect(rates.base, 'USD');
    expect(rates.nextUpdateUnix, 1792541902);
    // Integer rates like "USD": 1 must become doubles.
    expect(rates.rates['USD'], 1.0);
    expect(rates.rates['EUR'], 0.86);
  });

  test('converts between two non-base currencies', () {
    final rates = ExchangeRates.fromJson(json);

    final xof = CurrencyConverter.convert(
      amount: 10,
      rates: rates.rates,
      from: 'EUR',
      to: 'XOF',
    );

    expect(xof, closeTo(10 * 564.12 / 0.86, 1e-9));
  });
}
