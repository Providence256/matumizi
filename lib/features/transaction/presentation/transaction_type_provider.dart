import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter_riverpod/legacy.dart';

class TransactionTypeNotifier extends StateNotifier<TransactionType> {
  TransactionTypeNotifier() : super(TransactionType.expense);

  void toggleTransactionType(TransactionType type) {
    state = type;
  }
}

final transactionTypeProvider =
    StateNotifierProvider.autoDispose<TransactionTypeNotifier, TransactionType>(
      (ref) {
        return TransactionTypeNotifier();
      },
    );
