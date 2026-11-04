import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/transaction_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class TransactionController extends StateNotifier<TransactionFormData> {
  TransactionController() : super(TransactionFormData());

  void updateAmount(double? amount) {
    state = state.copyWith(amount: amount);
  }

  void updateReferenceAmount(double? amount) {
    state = state.copyWith(referenceAmount: amount);
  }

  void updateComment(String comment) {
    state = state.copyWith(comment: comment);
  }

  void updateCategory(Category? category) {
    state = state.copyWith(category: category);
  }

  void updateAccount(Account? account) {
    state = state.copyWith(account: account);
  }

  void updateDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  void updateTransactionType(TransactionType type) {
    state = state.copyWith(transactionType: type, category: null);
  }

  void updateCurrency(Currency? currency) {
    state = state.copyWith(currency: currency);
  }

  void updateRepeat(RecurrenceFrequency? repeat) {
    state = state.copyWith(repeat: () => repeat);
  }

  void addImage(String path) {
    if (state.imagePaths.length >= 3) return;
    state = state.copyWith(imagePaths: [...state.imagePaths, path]);
  }

  void removeImage(int index) {
    final newPaths = [...state.imagePaths]..removeAt(index);
    state = state.copyWith(imagePaths: newPaths);
  }

  /// Pre-fills the form to edit an existing transaction.
  void load(TransactionFormData data) {
    state = data;
  }

  void reset() {
    state = TransactionFormData();
  }
}

final transactionsFormProvider =
    StateNotifierProvider.autoDispose<
      TransactionController,
      TransactionFormData
    >((ref) {
      return TransactionController();
    });

final isCurrencyConversionProvider = Provider.autoDispose<bool>((ref) {
  final formData = ref.watch(transactionsFormProvider);
  final selectedCurrency = formData.currency;
  final accountCurrency = formData.account?.currency;

  return selectedCurrency != null &&
      accountCurrency != null &&
      selectedCurrency.code != accountCurrency.code;
});
