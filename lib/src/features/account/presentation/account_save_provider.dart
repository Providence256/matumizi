import 'dart:async';

import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account_state.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'account_save_provider.g.dart';

/// Saves and deletes accounts for the account screens.
@Riverpod(name: 'accountSaveProvider')
class AccountSaveController extends _$AccountSaveController {
  @override
  FutureOr<void> build() {}

  Future<void> addOrEditAccount(AccountState formData) async {
    if (!formData.isValid) {
      state = AsyncError(formData.validationError!, StackTrace.current);
      return;
    }
    final repository = ref.read(accountsRepositoryProvider);
    final id = formData.id ?? ref.read(idGeneratorProvider)();

    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => repository.addEditAccount(formData.toAccount(id)),
    );
    if (ref.mounted) state = result;
  }

  /// Deletes the account and its transactions. Transfers are kept for the
  /// other account's history and show it as "Deleted account".
  Future<void> deleteAccount(Account account) async {
    final accounts = ref.read(accountsRepositoryProvider);
    final transactions = ref.read(transactionRepositoryProvider);
    final recurring = ref.read(recurringRepositoryProvider);
    final attachments = ref.read(attachmentRepositoryProvider);

    // Its recurring series stop: they have nowhere to go.
    await recurring.deleteByAccount(account.id);
    final deleted = await transactions.deleteByAccount(account.id);
    await accounts.deleteAccount(account);
    for (final transaction in deleted) {
      for (final image in transaction.images) {
        await attachments.delete(image);
      }
    }
  }

  void reset() => state = const AsyncData(null);
}
