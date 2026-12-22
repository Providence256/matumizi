import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/adapters.dart';

class TransactionRepository {
  TransactionRepository(this._box);

  final Box<Transaction> _box;

  List<Transaction> getAll() {
    final list = _box.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));

    return list;
  }

  ValueListenable<Box<Transaction>> listenable() => _box.listenable();

  Stream<List<Transaction>> watchTransaction() async* {
    yield getAll();

    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  Future<void> saveTransaction(Transaction transaction) async {
    await _box.add(transaction);
  }

  Transaction? getById(String id) {
    for (final transaction in _box.values) {
      if (transaction.id == id) return transaction;
    }
    return null;
  }

  /// Replaces the stored transaction with the same id.
  Future<void> update(Transaction transaction) async {
    final index = _box.values.toList().indexWhere(
      (t) => t.id == transaction.id,
    );
    if (index < 0) throw StateError('Transaction ${transaction.id} not found');
    await _box.putAt(index, transaction);
  }

  Future<void> delete(String id) async {
    final index = _box.values.toList().indexWhere((t) => t.id == id);
    if (index >= 0) await _box.deleteAt(index);
  }

  int countByCategory(String categoryId) =>
      _box.values.where((t) => t.categoryId == categoryId).length;

  /// Deletes the account's transactions and returns them, so their
  /// attachments can be removed too.
  Future<List<Transaction>> deleteByAccount(String accountId) async {
    final deleted = <Transaction>[];
    final keys = <dynamic>[];
    for (final key in _box.keys) {
      final transaction = _box.get(key);
      if (transaction?.accountId == accountId) {
        keys.add(key);
        deleted.add(transaction!);
      }
    }
    await _box.deleteAll(keys);
    return deleted;
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final box = userBox<Transaction>(ref, HiveDataStore.transactionBoxName);
  return TransactionRepository(box);
});

final transactionListProvider = StreamProvider.autoDispose<List<Transaction>>((
  ref,
) {
  final transRepo = ref.watch(transactionRepositoryProvider);
  return transRepo.watchTransaction();
});
