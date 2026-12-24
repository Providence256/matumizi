// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:clock/clock.dart';
import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';

class TransferFormData {
  TransferFormData({
    this.id,
    this.transferFrom,
    this.transferTo,
    this.amountFrom,
    this.amountTo,
    DateTime? date,
    this.comment,
  }) : date = date ?? clock.now();

  final String? id;
  final Account? transferFrom;
  final Account? transferTo;
  final double? amountFrom;
  final double? amountTo;
  final DateTime date;
  final String? comment;

  Transfer toTransfer(String id) {
    if (!isValid) {
      throw StateError('Cannot create transfer from invalid form data');
    }

    return Transfer(
      id: id,
      fromAccountId: transferFrom!.id,
      toAccountId: transferTo!.id,
      fromCurrency: transferFrom!.currency,
      toCurrency: transferTo!.currency,
      amountFrom: amountFrom!,
      // Same currency: the receiving account gets exactly what was sent.
      amountTo: isCurrencyDifferent ? amountTo! : amountFrom!,
      date: date,
      comment: comment,
    );
  }

  @override
  String toString() {
    return 'TransferFormData(id: $id, tranferFrom: $transferFrom, tranferTo: $transferTo, amountFrom: $amountFrom, amountTo: $amountTo, date: $date, comment: $comment)';
  }

  @override
  bool operator ==(covariant TransferFormData other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.transferFrom == transferFrom &&
        other.transferTo == transferTo &&
        other.amountFrom == amountFrom &&
        other.amountTo == amountTo &&
        other.date == date &&
        other.comment == comment;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        transferFrom.hashCode ^
        transferTo.hashCode ^
        amountFrom.hashCode ^
        amountTo.hashCode ^
        date.hashCode ^
        comment.hashCode;
  }

  bool get isValid => validationError == null;

  AppException? get validationError {
    if (transferFrom == null) return AppException.accountRequired;
    if (transferTo == null) return AppException.accountRequired;
    if (transferFrom!.id == transferTo!.id) {
      return AppException.sameAccounts;
    }
    if (amountFrom == null || amountFrom! < 0.01) {
      return AppException.amountMin;
    }
    if (isCurrencyDifferent && (amountTo == null || amountTo! < 0.01)) {
      return AppException.convertedAmountMin;
    }

    // The balance check is done by AccountRepository.transfer against the
    // stored balance, which also accounts for the old amount when editing.
    return null;
  }

  TransferFormData copyWith({
    String? id,
    Account? transferFrom,
    Account? transferTo,
    double? amountFrom,
    double? amountTo,
    DateTime? date,
    String? comment,
  }) {
    return TransferFormData(
      id: id ?? this.id,
      transferFrom: transferFrom ?? this.transferFrom,
      transferTo: transferTo ?? this.transferTo,
      amountFrom: amountFrom ?? this.amountFrom,
      amountTo: amountTo ?? this.amountTo,
      date: date ?? this.date,
      comment: comment ?? this.comment,
    );
  }

  bool get isCurrencyDifferent =>
      transferFrom?.currency.code != transferTo?.currency.code;
}
