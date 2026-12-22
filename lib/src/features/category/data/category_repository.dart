import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/adapters.dart';

class CategoryRepository {
  CategoryRepository(this._box);
  final Box<Category> _box;

  List<Category> getAll() => _box.values.toList();

  List<Category> getCategoriesByType(TransactionType type) =>
      _box.values.where((cat) => cat.categoryType == type).toList();

  Stream<List<Category>> watchCategories() async* {
    yield getAll();

    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  Future<void> addOrEditCategory(Category category) async {
    final index = getAll().indexWhere((c) => c.id == category.id);

    if (index >= 0) {
      await _box.putAt(index, category);
    } else {
      await _box.add(category);
    }
  }

  Future<void> deleteCategory(Category category) async {
    final index = _box.values.toList().indexWhere((c) => c.id == category.id);
    if (index >= 0) {
      await _box.deleteAt(index);
    }
  }

  Future<void> seedCategories({
    required List<Category> categories,
    bool force = false,
  }) async {
    if (_box.isEmpty || force) {
      await _box.clear();
      await _box.addAll(categories);
    }
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final box = userBox<Category>(ref, HiveDataStore.categoryBoxName);
  return CategoryRepository(box);
});

final categoriesListProvider = StreamProvider.autoDispose<List<Category>>((
  ref,
) {
  final categoryRepo = ref.watch(categoryRepositoryProvider);

  return categoryRepo.watchCategories();
});

/// The category with this id, or null while loading or if it was deleted.
final categoryByIdProvider = Provider.autoDispose.family<Category?, String>((
  ref,
  id,
) {
  final categories = ref.watch(categoriesListProvider).value ?? const [];
  for (final category in categories) {
    if (category.id == id) return category;
  }
  return null;
});
