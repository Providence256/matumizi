import 'package:expense_tracker/core/storage/attachment_storage.dart';
import 'package:expense_tracker/features/account/data/account_repository.dart';
import 'package:expense_tracker/features/account/domain/account_state.dart';
import 'package:expense_tracker/features/recurring/data/recurring_repository.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

class AccountSaveProvider extends StateNotifier<AsyncValue<void>> {
  AccountSaveProvider({
    required AccountRepository repository,
    required TransactionRepository transactionRepo,
    RecurringRepository? recurringRepo,
    required AttachmentStorage attachments,
    required String Function() generatedId,
  }) : _accountRepo = repository,
       _transactionRepo = transactionRepo,
       _recurringRepo = recurringRepo,
       _attachments = attachments,
       _generateId = generatedId,
       super(AsyncValue.data(null));

  final AccountRepository _accountRepo;
  final TransactionRepository _transactionRepo;
  final RecurringRepository? _recurringRepo;
  final AttachmentStorage _attachments;
  final String Function() _generateId;

  Future<void> addOrEditAccount(AccountState formData) async {
    if (!formData.isValid) {
      state = AsyncValue.error(formData.validationError!, StackTrace.current);

      return;
    }

    state = AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final id = formData.id ?? _generateId();
      final account = formData.toAccount(id);

      await _accountRepo.addEditAccount(account);
    });
  }

  /// Deletes the account and its transactions. Transfers are kept for the
  /// other account's history and show it as "Deleted account".
  Future<void> deleteAccount(Account account) async {
    // Its recurring series stop: they have nowhere to go.
    await _recurringRepo?.deleteByAccount(account.id);
    final deleted = await _transactionRepo.deleteByAccount(account.id);
    await _accountRepo.deleteAccount(account);
    for (final transaction in deleted) {
      for (final image in transaction.images) {
        await _attachments.delete(image);
      }
    }
  }

  void reset() {
    state = AsyncValue.data(null);
  }
}

final accountSaveProvider =
    StateNotifierProvider.autoDispose<AccountSaveProvider, AsyncValue<void>>((
      ref,
    ) {
      final accountRepo = ref.watch(accountsRepositoryProvider);
      return AccountSaveProvider(
        repository: accountRepo,
        transactionRepo: ref.watch(transactionRepositoryProvider),
        recurringRepo: ref.watch(recurringRepositoryProvider),
        attachments: ref.watch(attachmentStorageProvider),
        generatedId: () => Uuid().v1(),
      );
    });
