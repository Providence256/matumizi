import 'package:matumizi/src/features/currency/domain/currency.dart';

class Transfer {
  Transfer({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.fromCurrency,
    required this.toCurrency,
    required this.amountFrom,
    required this.amountTo,
    required this.date,
    this.comment,
  });

  final String id;
  final String fromAccountId;
  final String toAccountId;

  /// Currencies of [amountFrom] / [amountTo], frozen at transfer time.
  final Currency fromCurrency;
  final Currency toCurrency;
  final double amountFrom;
  final double amountTo;
  final DateTime date;
  final String? comment;
}
