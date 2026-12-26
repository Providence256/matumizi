import 'package:matumizi/src/features/currency/domain/currency.dart';

class Transaction {
  Transaction({
    required this.id,
    this.comment,
    required this.categoryId,
    this.images = const [],
    required this.type,
    required this.date,
    required this.accountId,
    required this.accountCurrency,
    this.transactionCurrency,
    required this.amountInAccountCurr,
    this.amountInTransactionCurr,
    this.recurringId,
  });

  final String id;
  final String? comment;
  final String categoryId;
  final List<String> images;
  final TransactionType type;
  final DateTime date;
  final String accountId;

  /// Currency of [amountInAccountCurr], frozen when the transaction was made.
  final Currency accountCurrency;
  final Currency? transactionCurrency;
  final double amountInAccountCurr;
  final double? amountInTransactionCurr;

  /// The recurring series this transaction was generated from, if any.
  final String? recurringId;
}

enum TransactionType { expense, income }
