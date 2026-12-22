import 'package:matumizi/src/utils/time_of_day_x.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_form_data.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transfer_form_controller.g.dart';

/// The new / edit transfer form. Keyed by the transfer being edited, or
/// null for a new one.
@Riverpod(name: 'transferFormProvider')
class TransferFormController extends _$TransferFormController {
  @override
  TransferFormData build(Transfer? transfer) {
    if (transfer == null) return TransferFormData();
    final accountRepo = ref.read(accountsRepositoryProvider);
    return TransferFormData(
      id: transfer.id,
      // Null if the account was deleted: the user must pick another.
      transferFrom: accountRepo.getById(transfer.fromAccountId),
      transferTo: accountRepo.getById(transfer.toAccountId),
      amountFrom: transfer.amountFrom,
      amountTo: transfer.amountTo,
      date: transfer.date,
      comment: transfer.comment,
    );
  }

  void updateTransferFrom(Account? account) {
    state = state.copyWith(transferFrom: account);
  }

  void updateTransferTo(Account? account) {
    state = state.copyWith(transferTo: account);
  }

  void updateAmountFrom(double? amount) {
    state = state.copyWith(amountFrom: amount);
  }

  void updateAmountTo(double? amount) {
    state = state.copyWith(amountTo: amount);
  }

  /// The calendar gives a bare day: it gets a time, or the list would
  /// show 00:00.
  void updateDate(DateTime date) {
    state = state.copyWith(date: pickedDay(date, previous: state.date));
  }

  void updateComment(String comment) {
    state = state.copyWith(comment: comment);
  }

  void reset() {
    state = TransferFormData();
  }
}
