import 'package:clock/clock.dart';
import 'dart:async';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/debts/data/debts_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debt_controller.g.dart';

/// Writes of the debt screens. Each method returns whether it succeeded;
/// the error, if any, is in the state.
@riverpod
class DebtController extends _$DebtController {
  @override
  FutureOr<void> build() {}

  /// Creates a debt, or updates [existing].
  Future<bool> saveDebt({
    Debt? existing,
    required DebtDirection direction,
    required String person,
    required double amount,
    required Currency currency,
    required DateTime date,
    required DateTime? dueDate,
    required String? note,
  }) {
    final repository = ref.read(debtsRepositoryProvider);
    final debt =
        existing?.copyWith(
          direction: direction,
          person: person,
          amount: amount,
          currency: currency,
          date: date,
          dueDate: () => dueDate,
          note: () => note,
        ) ??
        Debt(
          id: ref.read(idGeneratorProvider)(),
          direction: direction,
          person: person,
          amount: amount,
          currency: currency,
          date: date,
          dueDate: dueDate,
          note: note,
          createdAt: clock.now(),
        );
    final analytics = ref.read(analyticsServiceProvider);
    return _run(() async {
      await repository.saveDebt(debt);
      if (existing == null) analytics.track(AnalyticsEvent.debtCreated);
    });
  }

  Future<bool> deleteDebt(String id) {
    final repository = ref.read(debtsRepositoryProvider);
    return _run(() => repository.deleteDebt(id));
  }

  Future<bool> addPayment({
    required String debtId,
    required double amount,
    String? note,
  }) {
    final repository = ref.read(debtsRepositoryProvider);
    final payment = DebtPayment(
      id: ref.read(idGeneratorProvider)(),
      debtId: debtId,
      amount: amount,
      date: clock.now(),
      note: (note?.isEmpty ?? true) ? null : note,
    );
    return _run(() => repository.addPayment(payment));
  }

  Future<bool> deletePayment(String id) {
    final repository = ref.read(debtsRepositoryProvider);
    return _run(() => repository.deletePayment(id));
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
