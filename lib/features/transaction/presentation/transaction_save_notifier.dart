import 'package:expense_tracker/core/domain/app_error.dart';
import 'package:expense_tracker/core/storage/attachment_storage.dart';
import 'package:expense_tracker/features/account/data/account_repository.dart';
import 'package:expense_tracker/features/budget/application/budget_alert_service.dart';
import 'package:expense_tracker/features/recurring/application/recurring_engine.dart';
import 'package:expense_tracker/features/recurring/data/recurring_repository.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/transaction_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

class TransactionSaveNotifier extends StateNotifier<AsyncValue<void>> {
  TransactionSaveNotifier({
    required TransactionRepository repository,
    required AccountRepository accountRepo,
    required AttachmentStorage attachments,
    required String Function() generatedId,
    BudgetAlertService? budgetAlerts,
    RecurringRepository? recurring,
    Future<void> Function()? onSeriesCreated,
  }) : _repository = repository,
       _budgetAlerts = budgetAlerts,
       _recurring = recurring,
       _onSeriesCreated = onSeriesCreated,
       _accountRepo = accountRepo,
       _attachments = attachments,
       _generateId = generatedId,
       super(AsyncValue.data(null));

  final TransactionRepository _repository;
  final AccountRepository _accountRepo;
  final AttachmentStorage _attachments;
  final String Function() _generateId;
  final BudgetAlertService? _budgetAlerts;
  final RecurringRepository? _recurring;

  /// E.g. run the recurring engine: a series started in the past has
  /// occurrences to catch up right away.
  final Future<void> Function()? _onSeriesCreated;

  /// Creates a transaction, or updates the one with `formData.id`.
  Future<void> saveTransaction(TransactionFormData formData) async {
    if (!formData.isValid) {
      state = AsyncValue.error(formData.validationError!, StackTrace.current);
      return;
    }

    state = AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final before = _repository.getAll();

      if (formData.isEditing) {
        await _update(formData);
      } else if (formData.repeat != null && _recurring != null) {
        final series = formData.toRecurring(_generateId());
        // The first occurrence, with the same id any device would give it.
        final transaction = formData.toTransaction(
          series.occurrenceId(series.startDate),
          recurringId: series.id,
        );
        await _applyToBalance(transaction);
        await _repository.saveTransaction(transaction);
        await _recurring.save(series);
        await _onSeriesCreated?.call();
      } else {
        final transaction = formData.toTransaction(_generateId());
        // Balance first: if the account no longer exists this throws and no
        // orphan transaction is recorded.
        await _applyToBalance(transaction);
        await _repository.saveTransaction(transaction);
      }

      await _budgetAlerts?.check(before: before, after: _repository.getAll());
    });
  }

  Future<void> _update(TransactionFormData formData) async {
    final previous = _repository.getById(formData.id!);
    if (previous == null) {
      throw AppError.transactionNotFound;
    }
    final updated = formData.toTransaction(previous.id);

    // Undo the old amount, then apply the new one. The account, type or
    // amount may all have changed.
    await _applyToBalance(previous, undo: true);
    try {
      await _applyToBalance(updated);
    } catch (_) {
      await _applyToBalance(previous);
      rethrow;
    }
    await _repository.update(updated);

    // Images removed while editing are only deleted now, so cancelling the
    // edit keeps the original attachments.
    for (final image in previous.images) {
      if (!updated.images.contains(image)) await _attachments.delete(image);
    }
  }

  /// Removes [transaction] and gives its amount back to the account.
  Future<void> deleteTransaction(Transaction transaction) async {
    // The account may have been deleted (with its transactions) meanwhile;
    // there is then no balance left to fix.
    if (_accountRepo.getById(transaction.accountId) != null) {
      await _applyToBalance(transaction, undo: true);
    }
    await _repository.delete(transaction.id);
    for (final image in transaction.images) {
      await _attachments.delete(image);
    }
  }

  Future<void> _applyToBalance(Transaction t, {bool undo = false}) {
    final type = undo
        ? (t.type == TransactionType.expense
              ? TransactionType.income
              : TransactionType.expense)
        : t.type;
    return _accountRepo.updateAccountBalance(
      t.accountId,
      t.amountInAccountCurr,
      type,
    );
  }

  void reset() {
    state = AsyncValue.data(null);
  }
}

final transactionSaveProvider =
    StateNotifierProvider.autoDispose<
      TransactionSaveNotifier,
      AsyncValue<void>
    >((ref) {
      final repository = ref.watch(transactionRepositoryProvider);
      final accountRepo = ref.watch(accountsRepositoryProvider);
      return TransactionSaveNotifier(
        repository: repository,
        accountRepo: accountRepo,
        attachments: ref.watch(attachmentStorageProvider),
        budgetAlerts: ref.watch(budgetAlertServiceProvider),
        recurring: ref.watch(recurringRepositoryProvider),
        onSeriesCreated: () async {
          await ref.read(recurringEngineProvider)?.run();
        },
        generatedId: () => Uuid().v1(),
      );
    });
