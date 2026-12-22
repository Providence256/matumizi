import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_type_provider.g.dart';

/// Expense or income tab of the Categories screen.
@Riverpod(name: 'transactionTypeProvider')
class TransactionTypeController extends _$TransactionTypeController {
  @override
  TransactionType build() => TransactionType.expense;

  void toggleTransactionType(TransactionType type) => state = type;
}
