// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';

import 'package:expense_tracker/core/domain/app_error.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/models/transaction.dart';

class TransactionFormData {
  TransactionFormData({
    this.id,
    this.amount,
    this.referenceAmount,
    this.comment = '',
    this.category,
    this.account,
    this.date,
    this.transactionType = TransactionType.expense,
    this.currency,
    this.imagePaths = const [],
    this.repeat,
    this.recurringId,
  });

  /// Id of the transaction being edited; null when creating one.
  final String? id;

  /// When creating: also start a series repeating at this frequency.
  final RecurrenceFrequency? repeat;

  /// The series the edited transaction belongs to, kept on save.
  final String? recurringId;
  final double? amount;
  final double? referenceAmount;
  final String comment;
  final Category? category;
  final Account? account;
  final DateTime? date;
  final TransactionType transactionType;
  final Currency? currency;
  final List<String> imagePaths;

  TransactionFormData copyWith({
    double? amount,
    double? referenceAmount,
    String? comment,
    Defaulted<Category?>? category = const Omit(),
    Account? account,
    DateTime? date,
    TransactionType? transactionType,
    Currency? currency,
    List<String>? imagePaths,
    // A function so "never" (null) can be chosen again.
    RecurrenceFrequency? Function()? repeat,
  }) {
    return TransactionFormData(
      id: id,
      recurringId: recurringId,
      repeat: repeat != null ? repeat() : this.repeat,
      amount: amount ?? this.amount,
      referenceAmount: referenceAmount ?? this.referenceAmount,
      comment: comment ?? this.comment,
      category: category is Omit ? this.category : category as Category?,
      account: account ?? this.account,
      date: date ?? this.date,
      transactionType: transactionType ?? this.transactionType,
      currency: currency ?? this.currency,
      imagePaths: imagePaths ?? this.imagePaths,
    );
  }

  /// Form pre-filled with [transaction], for editing it. [account] and
  /// [category] are the current ones looked up from its ids.
  factory TransactionFormData.fromTransaction(
    Transaction transaction, {
    required Account? account,
    required Category? category,
  }) {
    final converted = transaction.amountInTransactionCurr != null;
    return TransactionFormData(
      id: transaction.id,
      // With a conversion, "amount" is what was paid in the other currency
      // and "referenceAmount" what it cost in the account's currency.
      amount: converted
          ? transaction.amountInTransactionCurr
          : transaction.amountInAccountCurr,
      referenceAmount: converted ? transaction.amountInAccountCurr : null,
      comment: transaction.comment ?? '',
      category: category,
      account: account,
      date: transaction.date,
      transactionType: transaction.type,
      currency: transaction.transactionCurrency ?? transaction.accountCurrency,
      imagePaths: transaction.images,
      recurringId: transaction.recurringId,
    );
  }

  bool get isEditing => id != null;

  Transaction toTransaction(String id, {String? recurringId}) {
    if (!isValid) {
      throw StateError('Cannot create transaction from invalid form data');
    }

    final effectiveAmount = _calculateEffectiveAmount();

    return Transaction(
      id: id,
      categoryId: category!.id,
      type: transactionType,
      date: date!,
      accountId: account!.id,
      accountCurrency: account!.currency,
      comment: comment,
      images: imagePaths,
      transactionCurrency: _needsCurrencyConversion ? currency : null,
      amountInAccountCurr: effectiveAmount.accountAmount,
      amountInTransactionCurr: effectiveAmount.transactionAmount,
      recurringId: recurringId ?? this.recurringId,
    );
  }

  /// The series started by this new transaction ([repeat] must be set). Its
  /// first occurrence is the transaction itself.
  RecurringTransaction toRecurring(String id) {
    final transaction = toTransaction(id);
    final series = RecurringTransaction(
      id: id,
      type: transaction.type,
      amountInAccountCurr: transaction.amountInAccountCurr,
      transactionCurrency: transaction.transactionCurrency,
      amountInTransactionCurr: transaction.amountInTransactionCurr,
      accountId: transaction.accountId,
      accountCurrency: transaction.accountCurrency,
      categoryId: transaction.categoryId,
      comment: transaction.comment,
      frequency: repeat!,
      startDate: transaction.date,
    );
    return series.copyWith(nextDate: series.occurrenceAfter(series.startDate));
  }

  bool get isValid => validationError == null;

  AppError? get validationError {
    if (amount == null || amount! < 0.01) {
      return AppError.amountMin;
    }
    if (amount! > 100000000) {
      return AppError.amountMax;
    }
    if (account == null) return AppError.accountRequired;
    if (category == null) return AppError.categoryRequired;
    if (date == null) return AppError.dateRequired;
    if (_needsCurrencyConversion && referenceAmount == null) {
      return AppError.referenceAmountRequired;
    }

    return null;
  }

  bool get _needsCurrencyConversion =>
      currency != null &&
      account != null &&
      currency!.code != account!.currency.code;

  ({double accountAmount, double? transactionAmount})
  _calculateEffectiveAmount() {
    if (_needsCurrencyConversion) {
      return (accountAmount: referenceAmount!, transactionAmount: amount);
    }
    return (accountAmount: amount!, transactionAmount: null);
  }
}

typedef Defaulted<T> = FutureOr<T>;

final class Omit<T> implements Future<T> {
  const Omit();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}
