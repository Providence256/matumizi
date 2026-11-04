import 'package:expense_tracker/features/account/data/account_repository.dart';
import 'package:expense_tracker/features/transfer/data/transfer_repository.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/features/transfer/domain/transfer_form_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

class TransferSaveNotifier extends StateNotifier<AsyncValue<void>> {
  TransferSaveNotifier({
    required TransferRepository repository,
    required AccountRepository accountRepo,
    required String Function() generatedId,
  }) : _repository = repository,
       _accountRepository = accountRepo,
       _generateId = generatedId,
       super(AsyncValue.data(null));

  final TransferRepository _repository;
  final AccountRepository _accountRepository;
  final String Function() _generateId;

  Future<void> createTransfer(TransferFormData formData) async {
    if (!formData.isValid) {
      state = AsyncValue.error(formData.validationError!, StackTrace.current);
      return;
    }

    state = AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final previous = formData.id != null
          ? _repository.getById(formData.id!)
          : null;
      final transfer = formData.toTransfer(formData.id ?? _generateId());

      // Editing: undo the old transfer first so the balance check below
      // sees the real available amount.
      if (previous != null) {
        await _accountRepository.revertTransfer(previous);
      }

      try {
        await _accountRepository.transfer(transfer);
      } catch (_) {
        // Restore the old transfer's effect so balances stay consistent.
        if (previous != null) {
          await _accountRepository.transfer(previous);
        }
        rethrow;
      }

      // Only record the transfer once the balances were actually updated.
      await _repository.saveTransfer(transfer);
    });
  }

  /// Removes [transfer] and moves the money back. Accounts deleted since
  /// are skipped by [AccountRepository.revertTransfer].
  Future<void> deleteTransfer(Transfer transfer) async {
    await _accountRepository.revertTransfer(transfer);
    await _repository.delete(transfer.id);
  }

  void reset() {
    state = AsyncValue.data(null);
  }
}

final transferSaveProvider =
    StateNotifierProvider.autoDispose<TransferSaveNotifier, AsyncValue<void>>((
      ref,
    ) {
      final repository = ref.watch(transferRepositoryProvider);
      final accountRepo = ref.watch(accountsRepositoryProvider);
      return TransferSaveNotifier(
        repository: repository,
        accountRepo: accountRepo,
        generatedId: () => Uuid().v1(),
      );
    });
