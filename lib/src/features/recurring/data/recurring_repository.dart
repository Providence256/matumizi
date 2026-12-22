import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

class RecurringRepository {
  RecurringRepository(this._box);

  final Box<RecurringTransaction> _box;

  /// Soonest first.
  List<RecurringTransaction> getAll() =>
      _box.values.toList()..sort((a, b) => a.nextDue.compareTo(b.nextDue));

  Stream<List<RecurringTransaction>> watchAll() async* {
    yield getAll();
    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  RecurringTransaction? getById(String id) {
    for (final recurring in _box.values) {
      if (recurring.id == id) return recurring;
    }
    return null;
  }

  /// Adds [recurring], or replaces the stored one with the same id.
  Future<void> save(RecurringTransaction recurring) async {
    final index = _box.values.toList().indexWhere((r) => r.id == recurring.id);
    if (index >= 0) {
      await _box.putAt(index, recurring);
    } else {
      await _box.add(recurring);
    }
  }

  Future<void> delete(String id) async {
    final index = _box.values.toList().indexWhere((r) => r.id == id);
    if (index >= 0) await _box.deleteAt(index);
  }

  /// When an account is deleted, its series stop too.
  Future<void> deleteByAccount(String accountId) async {
    final keys = [
      for (final key in _box.keys)
        if (_box.get(key)?.accountId == accountId) key,
    ];
    await _box.deleteAll(keys);
  }

  int countByCategory(String categoryId) =>
      _box.values.where((r) => r.categoryId == categoryId).length;
}

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository(
    userBox<RecurringTransaction>(ref, HiveDataStore.recurringBoxName),
  );
});

final recurringListProvider =
    StreamProvider.autoDispose<List<RecurringTransaction>>((ref) {
      return ref.watch(recurringRepositoryProvider).watchAll();
    });
