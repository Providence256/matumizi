import 'dart:async';

import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

class GoalsRepository {
  GoalsRepository(this._goals, this._contributions);

  final Box<SavingsGoal> _goals;
  final Box<GoalContribution> _contributions;

  /// Every goal with its progress, oldest goal first.
  List<GoalProgress> getAll() {
    final contributions = _contributions.values.toList();
    final goals = _goals.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return [for (final goal in goals) GoalProgress(goal, contributions)];
  }

  GoalProgress? getById(String id) {
    for (final progress in getAll()) {
      if (progress.goal.id == id) return progress;
    }
    return null;
  }

  /// Emits again when a goal or a contribution changes.
  Stream<List<GoalProgress>> watchAll() async* {
    yield getAll();
    final changes = StreamController<void>();
    final subscriptions = [
      _goals.watch().listen((_) => changes.add(null)),
      _contributions.watch().listen((_) => changes.add(null)),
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

  Future<void> saveGoal(SavingsGoal goal) async {
    final index = _goals.values.toList().indexWhere((g) => g.id == goal.id);
    if (index >= 0) {
      await _goals.putAt(index, goal);
    } else {
      await _goals.add(goal);
    }
  }

  /// The goal and its history.
  Future<void> deleteGoal(String id) async {
    final keys = [
      for (final key in _contributions.keys)
        if (_contributions.get(key)?.goalId == id) key,
    ];
    await _contributions.deleteAll(keys);
    final index = _goals.values.toList().indexWhere((g) => g.id == id);
    if (index >= 0) await _goals.deleteAt(index);
  }

  Future<void> addContribution(GoalContribution contribution) =>
      _contributions.add(contribution);

  Future<void> deleteContribution(String id) async {
    final index = _contributions.values.toList().indexWhere((c) => c.id == id);
    if (index >= 0) await _contributions.deleteAt(index);
  }
}

final goalsRepositoryProvider = Provider<GoalsRepository>((ref) {
  return GoalsRepository(
    userBox<SavingsGoal>(ref, HiveDataStore.goalBoxName),
    userBox<GoalContribution>(ref, HiveDataStore.goalContributionBoxName),
  );
});

final goalsProvider = StreamProvider.autoDispose<List<GoalProgress>>((ref) {
  return ref.watch(goalsRepositoryProvider).watchAll();
});

final goalProvider = Provider.autoDispose.family<GoalProgress?, String>((
  ref,
  id,
) {
  final goals = ref.watch(goalsProvider).value ?? const [];
  for (final goal in goals) {
    if (goal.goal.id == id) return goal;
  }
  return null;
});
