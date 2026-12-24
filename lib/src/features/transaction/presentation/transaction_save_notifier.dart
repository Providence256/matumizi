import 'dart:async';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/budget/application/budget_alert_service.dart';
import 'package:matumizi/src/features/recurring/application/recurring_engine.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_state.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_save_notifier.g.dart';

/// Saves and deletes transactions, keeping the account balances in step.
@Riverpod(name: 'transactionSaveProvider')
class TransactionSaveController extends _$TransactionSaveController {
  @override
  FutureOr<void> build() {}

  /// Creates a transaction, or updates the one with `formData.id`.
  Future<void> saveTransaction(TransactionFormData formData) async {
    if (!formData.isValid) {
      state = AsyncError(formData.validationError!, StackTrace.current);
      return;
    }
    // Read before the first await: the screen may close meanwhile.
    final repository = ref.read(transactionRepositoryProvider);
    final accounts = ref.read(accountsRepositoryProvider);
    final attachments = ref.read(attachmentRepositoryProvider);
    final budgetAlerts = ref.read(budgetAlertServiceProvider);
    final generateId = ref.read(idGeneratorProvider);
    final recurring = formData.repeat == null
        ? null
        : ref.read(recurringRepositoryProvider);
    final engine = recurring == null ? null : ref.read(recurringEngineProvider);
    final review = ref.read(reviewServiceProvider);
    final analytics = ref.read(analyticsServiceProvider);
    var first = false;

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final before = repository.getAll();
      first = before.isEmpty;

      if (formData.isEditing) {
        await _update(formData, repository, accounts, attachments);
      } else if (recurring != null) {
        final series = formData.toRecurring(generateId());
        // The first occurrence, with the same id any device would give it.
        final transaction = formData.toTransaction(
          series.occurrenceId(series.startDate),
          recurringId: series.id,
        );
        await _applyToBalance(accounts, transaction);
        await repository.saveTransaction(transaction);
        await recurring.save(series);
        // A series started in the past has occurrences to catch up now.
        await engine?.run();
      } else {
        final transaction = formData.toTransaction(generateId());
        // Balance first: if the account no longer exists this throws and no
        // orphan transaction is recorded.
        await _applyToBalance(accounts, transaction);
        await repository.saveTransaction(transaction);
      }

      await budgetAlerts.check(before: before, after: repository.getAll());
    });
    if (ref.mounted) state = result;
    // A new transaction saved: a good moment to (maybe) ask for a review.
    if (!result.hasError && !formData.isEditing) {
      unawaited(review?.onPositiveMoment());
      analytics.track(
        AnalyticsEvent.transactionAdded(
          type: formData.transactionType,
          withPhoto: formData.imagePaths.isNotEmpty,
          recurring: formData.repeat != null,
        ),
      );
      if (first) analytics.track(AnalyticsEvent.firstTransactionAdded);
    }
  }

  static Future<void> _update(
    TransactionFormData formData,
    TransactionRepository repository,
    AccountRepository accounts,
    AttachmentRepository attachments,
  ) async {
    final previous = repository.getById(formData.id!);
    if (previous == null) {
      throw AppException.transactionNotFound;
    }
    final updated = formData.toTransaction(previous.id);

    // Undo the old amount, then apply the new one. The account, type or
    // amount may all have changed.
    await _applyToBalance(accounts, previous, undo: true);
    try {
      await _applyToBalance(accounts, updated);
    } catch (_) {
      await _applyToBalance(accounts, previous);
      rethrow;
    }
    await repository.update(updated);

    // Images removed while editing are only deleted now, so cancelling the
    // edit keeps the original attachments.
    for (final image in previous.images) {
      if (!updated.images.contains(image)) await attachments.delete(image);
    }
  }

  /// Removes [transaction] and gives its amount back to the account.
  Future<void> deleteTransaction(Transaction transaction) async {
    final repository = ref.read(transactionRepositoryProvider);
    final accounts = ref.read(accountsRepositoryProvider);
    final attachments = ref.read(attachmentRepositoryProvider);

    // The account may have been deleted (with its transactions) meanwhile;
    // there is then no balance left to fix.
    if (accounts.getById(transaction.accountId) != null) {
      await _applyToBalance(accounts, transaction, undo: true);
    }
    await repository.delete(transaction.id);
    for (final image in transaction.images) {
      await attachments.delete(image);
    }
  }

  static Future<void> _applyToBalance(
    AccountRepository accounts,
    Transaction t, {
    bool undo = false,
  }) {
    final type = undo
        ? (t.type == TransactionType.expense
              ? TransactionType.income
              : TransactionType.expense)
        : t.type;
    return accounts.updateAccountBalance(
      t.accountId,
      t.amountInAccountCurr,
      type,
    );
  }

  void reset() => state = const AsyncData(null);
}
