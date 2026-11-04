import 'package:expense_tracker/features/account/data/account_repository.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/features/transfer/domain/transfer_form_data.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:flutter_riverpod/legacy.dart';

class TransferFormController extends StateNotifier<TransferFormData> {
  TransferFormController() : super(TransferFormData());

  TransferFormController.fromState(super.initialState);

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

  void updateDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  void updateComment(String comment) {
    state = state.copyWith(comment: comment);
  }

  void reset() {
    state = TransferFormData();
  }
}

final transferFormProvider = StateNotifierProvider.autoDispose
    .family<TransferFormController, TransferFormData, Transfer?>((
      ref,
      transfer,
    ) {
      if (transfer != null) {
        final accountRepo = ref.read(accountsRepositoryProvider);
        return TransferFormController.fromState(
          TransferFormData(
            id: transfer.id,
            // Null if the account was deleted: the user must pick another.
            transferFrom: accountRepo.getById(transfer.fromAccountId),
            transferTo: accountRepo.getById(transfer.toAccountId),
            amountFrom: transfer.amountFrom,
            amountTo: transfer.amountTo,
            date: transfer.date,
            comment: transfer.comment,
          ),
        );
      }

      return TransferFormController();
    });
