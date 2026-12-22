// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:matumizi/src/features/currency/domain/currency.dart';

class CurrencyConvertorState {
  CurrencyConvertorState({required this.currency, required this.amount});
  final Currency currency;
  final double amount;

  @override
  String toString() =>
      'CurrencyConvertorState(currency: $currency, amount: $amount)';

  @override
  bool operator ==(covariant CurrencyConvertorState other) {
    if (identical(this, other)) return true;

    return other.currency == currency && other.amount == amount;
  }

  @override
  int get hashCode => currency.hashCode ^ amount.hashCode;
}
