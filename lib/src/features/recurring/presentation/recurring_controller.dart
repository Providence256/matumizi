import 'dart:async';

import 'package:matumizi/src/features/recurring/application/recurring_engine.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recurring_controller.g.dart';

/// Writes of the edit recurring screen. Each method returns whether it
/// succeeded; the error, if any, is in the state.
@riverpod
class RecurringController extends _$RecurringController {
  @override
  FutureOr<void> build() {}

  Future<bool> updateSeries(
    RecurringTransaction old, {
    required double amount,
    required DateTime? endDate,
    required bool isActive,
    required RecurrenceFrequency frequency,
    required int interval,
  }) {
    final repository = ref.read(recurringRepositoryProvider);
    final engine = ref.read(recurringEngineProvider);
    var updated = old.copyWith(
      amountInAccountCurr: amount,
      // A series paid in another currency keeps the same rate.
      amountInTransactionCurr: old.amountInTransactionCurr == null
          ? null
          : old.amountInTransactionCurr! * amount / old.amountInAccountCurr,
      endDate: () => endDate,
      isActive: isActive,
    );
    if (frequency != old.frequency || interval != old.interval) {
      // A new rule starts from the next occurrence, so occurrences already
      // created keep their dates (and ids).
      updated = updated.copyWith(
        frequency: frequency,
        interval: interval,
        startDate: old.nextDue,
        nextDate: old.nextDue,
      );
    }
    return _run(() async {
      await repository.save(updated);
      // Resumed or moved earlier: some occurrences may be due already.
      await engine?.run();
    });
  }

  /// Stops the series; the transactions it created are kept.
  Future<bool> deleteSeries(String id) {
    final repository = ref.read(recurringRepositoryProvider);
    return _run(() => repository.delete(id));
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
