import 'package:hive/hive.dart';

part 'exchange_rates.g.dart';

@HiveType(typeId: 5)
class ExchangeRates {
  ExchangeRates({
    required this.base,
    required this.rates,
    required this.nextUpdateUnix,
  });

  @HiveField(0)
  final String base;
  @HiveField(1)
  final Map<String, double> rates;
  @HiveField(2)
  final int nextUpdateUnix;

  factory ExchangeRates.fromJson(Map<String, dynamic> json) {
    final rawRates = json['rates'] as Map<String, dynamic>;

    return ExchangeRates(
      base: json['base_code'],
      nextUpdateUnix: json['time_next_update_unix'],
      rates: rawRates.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
    );
  }
}
