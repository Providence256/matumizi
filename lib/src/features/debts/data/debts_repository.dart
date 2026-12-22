import 'dart:async';

import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

class DebtsRepository {
  DebtsRepository(this._debts, this._payments);

  final Box<Debt> _debts;
  final Box<DebtPayment> _payments;

  /// Every debt with its repayments, most recent loan first.
  List<DebtProgress> getAll() {
    final payments = _payments.values.toList();
    final debts = _debts.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return [for (final debt in debts) DebtProgress(debt, payments)];
  }

  DebtProgress? getById(String id) {
    for (final progress in getAll()) {
      if (progress.debt.id == id) return progress;
    }
    return null;
  }

  /// Emits again when a debt or a repayment changes.
  Stream<List<DebtProgress>> watchAll() async* {
    yield getAll();
    final changes = StreamController<void>();
    final subscriptions = [
      _debts.watch().listen((_) => changes.add(null)),
      _payments.watch().listen((_) => changes.add(null)),
    ];
    try {
      await for (final _ in changes.stream) {
        yield getAll();
      }
    } finally {
      for (final s in subscriptions) {
        await s.cancel();
      }
      await changes.close();
    }
  }

  Future<void> saveDebt(Debt debt) async {
    final index = _debts.values.toList().indexWhere((d) => d.id == debt.id);
    if (index >= 0) {
      await _debts.putAt(index, debt);
    } else {
      await _debts.add(debt);
    }
  }

  /// The debt and its repayments.
  Future<void> deleteDebt(String id) async {
    final keys = [
      for (final key in _payments.keys)
        if (_payments.get(key)?.debtId == id) key,
    ];
    await _payments.deleteAll(keys);
    final index = _debts.values.toList().indexWhere((d) => d.id == id);
    if (index >= 0) await _debts.deleteAt(index);
  }

  Future<void> addPayment(DebtPayment payment) => _payments.add(payment);

  Future<void> deletePayment(String id) async {
    final index = _payments.values.toList().indexWhere((p) => p.id == id);
    if (index >= 0) await _payments.deleteAt(index);
  }
}

final debtsRepositoryProvider = Provider<DebtsRepository>((ref) {
  return DebtsRepository(
    userBox<Debt>(ref, HiveDataStore.debtBoxName),
    userBox<DebtPayment>(ref, HiveDataStore.debtPaymentBoxName),
  );
});

final debtsProvider = StreamProvider.autoDispose<List<DebtProgress>>((ref) {
  return ref.watch(debtsRepositoryProvider).watchAll();
});

final debtProvider = Provider.autoDispose.family<DebtProgress?, String>((
  ref,
  id,
) {
  final debts = ref.watch(debtsProvider).value ?? const [];
  for (final debt in debts) {
    if (debt.debt.id == id) return debt;
  }
  return null;
});
