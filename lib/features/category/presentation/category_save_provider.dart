import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_form_state.dart';
import 'package:expense_tracker/features/recurring/data/recurring_repository.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

class CategorySaveProvider extends StateNotifier<AsyncValue<void>> {
  CategorySaveProvider({
    required CategoryRepository repository,
    required TransactionRepository transactionRepo,
    RecurringRepository? recurringRepo,
    required String Function() generatedId,
  }) : _categoryRepo = repository,
       _transactionRepo = transactionRepo,
       _recurringRepo = recurringRepo,
       _generatedId = generatedId,
       super(AsyncValue.data(null));

  final CategoryRepository _categoryRepo;
  final TransactionRepository _transactionRepo;
  final RecurringRepository? _recurringRepo;
  final String Function() _generatedId;

  Future<void> addOrEditCategory(CategoryFormState formData) async {
    if (!formData.isValid) {
      state = AsyncValue.error(formData.validationError!, StackTrace.current);

      return;
    }

    state = AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final id = formData.id ?? _generatedId();
      final category = formData.toCategory(id);

      await _categoryRepo.addOrEditCategory(category);
    });
  }

  /// Throws a [CategoryInUseException] if transactions still use it.
  Future<void> deleteCategory(Category category) async {
    // Recurring series would keep creating transactions in it.
    final count =
        _transactionRepo.countByCategory(category.id) +
        (_recurringRepo?.countByCategory(category.id) ?? 0);
    if (count > 0) throw CategoryInUseException(count);

    await _categoryRepo.deleteCategory(category);
  }

  void reset() {
    state = AsyncValue.data(null);
  }
}

class CategoryInUseException implements Exception {
  CategoryInUseException(this.transactionCount);

  final int transactionCount;

  @override
  String toString() => 'CategoryInUseException($transactionCount)';
}

final categorySaveProvider =
    StateNotifierProvider.autoDispose<CategorySaveProvider, AsyncValue<void>>((
      ref,
    ) {
      final categoryRepo = ref.read(categoryRepositoryProvider);
      return CategorySaveProvider(
        repository: categoryRepo,
        transactionRepo: ref.read(transactionRepositoryProvider),
        recurringRepo: ref.read(recurringRepositoryProvider),
        generatedId: () => Uuid().v1(),
      );
    });
