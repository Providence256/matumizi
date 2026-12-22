import 'package:matumizi/src/utils/time_of_day_x.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_controller.g.dart';

/// The add / edit transaction form. An edit is pre-filled with [load].
@Riverpod(name: 'transactionsFormProvider')
class TransactionController extends _$TransactionController {
  @override
  TransactionFormData build() => TransactionFormData();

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

  /// The calendar gives a bare day: it gets a time, or the list would
  /// show 00:00.
  void updateDate(DateTime date) {
    state = state.copyWith(date: pickedDay(date, previous: state.date));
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

final isCurrencyConversionProvider = Provider.autoDispose<bool>((ref) {
  final formData = ref.watch(transactionsFormProvider);
  final selectedCurrency = formData.currency;
  final accountCurrency = formData.account?.currency;

  return selectedCurrency != null &&
      accountCurrency != null &&
      selectedCurrency.code != accountCurrency.code;
});
