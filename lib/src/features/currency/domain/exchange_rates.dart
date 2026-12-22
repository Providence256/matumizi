import 'package:hive/hive.dart';

part 'exchange_rates.g.dart';

@HiveType(typeId: 5)
class ExchangeRates {
  ExchangeRates({
    required this.base,
    required this.rates,
    required this.nextUpdateUnix,
    this.lastUpdateUnix,
  });

  @HiveField(0)
  final String base;
  @HiveField(1)
  final Map<String, double> rates;
  @HiveField(2)
  final int nextUpdateUnix;

  /// When the source published them; missing in rates cached by older
  /// versions.
  @HiveField(3)
  final int? lastUpdateUnix;

  /// The day of these rates. The source publishes once a day: without
  /// [lastUpdateUnix], the day before the next update.
  DateTime get publishedAt => DateTime.fromMillisecondsSinceEpoch(
    (lastUpdateUnix ?? nextUpdateUnix - Duration.secondsPerDay) * 1000,
  );

  factory ExchangeRates.fromJson(Map<String, dynamic> json) {
    final rawRates = json['rates'] as Map<String, dynamic>;

    return ExchangeRates(
      base: json['base_code'],
      nextUpdateUnix: json['time_next_update_unix'],
      lastUpdateUnix: json['time_last_update_unix'] as int?,
      rates: rawRates.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
    );
  }
}
