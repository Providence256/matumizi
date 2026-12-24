import 'dart:async';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/transfer/data/transfer_repository.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_form_data.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transfer_save_notifier.g.dart';

/// Saves and deletes transfers, moving the money between the accounts.
@Riverpod(name: 'transferSaveProvider')
class TransferSaveController extends _$TransferSaveController {
  @override
  FutureOr<void> build() {}

  Future<void> createTransfer(TransferFormData formData) async {
    if (!formData.isValid) {
      state = AsyncError(formData.validationError!, StackTrace.current);
      return;
    }
    final repository = ref.read(transferRepositoryProvider);
    final accounts = ref.read(accountsRepositoryProvider);
    final id = formData.id ?? ref.read(idGeneratorProvider)();
    final analytics = ref.read(analyticsServiceProvider);

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final previous = formData.id != null
          ? repository.getById(formData.id!)
          : null;
      final transfer = formData.toTransfer(id);

      // Editing: undo the old transfer first so the balance check below
      // sees the real available amount.
      if (previous != null) {
        await accounts.revertTransfer(previous);
      }

      try {
        await accounts.transfer(transfer);
      } catch (_) {
        // Restore the old transfer's effect so balances stay consistent.
        if (previous != null) {
          await accounts.transfer(previous);
        }
        rethrow;
      }

      // Only record the transfer once the balances were actually updated.
      await repository.saveTransfer(transfer);
    });
    if (ref.mounted) state = result;
    if (!result.hasError && formData.id == null) {
      analytics.track(AnalyticsEvent.transferAdded);
    }
  }

  /// Removes [transfer] and moves the money back. Accounts deleted since
  /// are skipped by [AccountRepository.revertTransfer].
  Future<void> deleteTransfer(Transfer transfer) async {
    final repository = ref.read(transferRepositoryProvider);
    await ref.read(accountsRepositoryProvider).revertTransfer(transfer);
    await repository.delete(transfer.id);
  }

  void reset() => state = const AsyncData(null);
}
