import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class TransactionListController
    extends StateNotifier<AsyncValue<List<Transaction>>> {
  TransactionListController(this.transRepo) : super(AsyncValue.data([])) {
    _loadTransactions();
  }

  final TransactionRepository transRepo;

  void _loadTransactions() {
    state = AsyncValue.data(transRepo.getAll());
  }
}
