import 'dart:async';

import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/presentation/category_form_state.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'category_save_provider.g.dart';

/// Saves and deletes categories for the category screens.
@Riverpod(name: 'categorySaveProvider')
class CategorySaveController extends _$CategorySaveController {
  @override
  FutureOr<void> build() {}

  Future<void> addOrEditCategory(CategoryFormState formData) async {
    if (!formData.isValid) {
      state = AsyncError(formData.validationError!, StackTrace.current);
      return;
    }
    final repository = ref.read(categoryRepositoryProvider);
    final id = formData.id ?? ref.read(idGeneratorProvider)();

    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => repository.addOrEditCategory(formData.toCategory(id)),
    );
    if (ref.mounted) state = result;
  }

  /// Throws a [CategoryInUseException] if transactions still use it.
  Future<void> deleteCategory(Category category) async {
    // Recurring series would keep creating transactions in it.
    final count =
        ref.read(transactionRepositoryProvider).countByCategory(category.id) +
        ref.read(recurringRepositoryProvider).countByCategory(category.id);
    if (count > 0) throw CategoryInUseException(count);

    await ref.read(categoryRepositoryProvider).deleteCategory(category);
  }

  void reset() => state = const AsyncData(null);
}

class CategoryInUseException implements Exception {
  CategoryInUseException(this.transactionCount);

  final int transactionCount;

  @override
  String toString() => 'CategoryInUseException($transactionCount)';
}
