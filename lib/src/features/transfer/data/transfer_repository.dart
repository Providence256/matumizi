import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

class TransferRepository {
  TransferRepository(this._box);
  final Box<Transfer> _box;

  List<Transfer> getAll() => _box.values.toList();

  Stream<List<Transfer>> watchAllTranfers() async* {
    yield getAll();

    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  Transfer? getById(String id) {
    for (final transfer in _box.values) {
      if (transfer.id == id) return transfer;
    }
    return null;
  }

  Future<void> delete(String id) async {
    final index = getAll().indexWhere((t) => t.id == id);
    if (index >= 0) await _box.deleteAt(index);
  }

  /// Adds [transfer], or replaces the stored one with the same id.
  Future<void> saveTransfer(Transfer transfer) async {
    final index = getAll().indexWhere((t) => t.id == transfer.id);

    if (index >= 0) {
      await _box.putAt(index, transfer);
    } else {
      await _box.add(transfer);
    }
  }
}

final transferRepositoryProvider = Provider<TransferRepository>((ref) {
  final box = userBox<Transfer>(ref, HiveDataStore.transferBoxName);

  return TransferRepository(box);
});

final transferListProvider = StreamProvider.autoDispose<List<Transfer>>((ref) {
  final tranferRepo = ref.watch(transferRepositoryProvider);

  return tranferRepo.watchAllTranfers();
});
