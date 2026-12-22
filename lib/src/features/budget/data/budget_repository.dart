import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

class BudgetRepository {
  BudgetRepository(this._box);

  final Box<Budget> _box;

  /// Oldest first, so new budgets appear at the bottom of the list.
  List<Budget> getAll() =>
      _box.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  Stream<List<Budget>> watchAll() async* {
    yield getAll();

    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  /// Adds [budget], or replaces the stored one with the same id.
  Future<void> save(Budget budget) async {
    final index = _box.values.toList().indexWhere((b) => b.id == budget.id);

    if (index >= 0) {
      await _box.putAt(index, budget);
    } else {
      await _box.add(budget);
    }
  }

  Future<void> delete(String id) async {
    final index = _box.values.toList().indexWhere((b) => b.id == id);
    if (index >= 0) await _box.deleteAt(index);
  }
}

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(userBox<Budget>(ref, HiveDataStore.budgetBoxName));
});

final budgetListProvider = StreamProvider.autoDispose<List<Budget>>((ref) {
  return ref.watch(budgetRepositoryProvider).watchAll();
});
