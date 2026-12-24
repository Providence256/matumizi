import 'package:clock/clock.dart';
import 'dart:async';
import 'dart:ui';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'goal_controller.g.dart';

/// Writes of the savings goal screens. Each method returns whether it
/// succeeded; the error, if any, is in the state.
@riverpod
class GoalController extends _$GoalController {
  @override
  FutureOr<void> build() {}

  /// Creates a goal, or updates [existing].
  Future<bool> saveGoal({
    SavingsGoal? existing,
    required String name,
    required double target,
    required Currency currency,
    required DateTime? deadline,
    required Color color,
  }) {
    final repository = ref.read(goalsRepositoryProvider);
    final goal =
        existing?.copyWith(
          name: name,
          target: target,
          currency: currency,
          deadline: () => deadline,
          color: color,
        ) ??
        SavingsGoal(
          id: ref.read(idGeneratorProvider)(),
          name: name,
          target: target,
          currency: currency,
          deadline: deadline,
          color: color,
          createdAt: clock.now(),
        );
    final analytics = ref.read(analyticsServiceProvider);
    return _run(() async {
      await repository.saveGoal(goal);
      if (existing == null) analytics.track(AnalyticsEvent.goalCreated);
    });
  }

  Future<bool> deleteGoal(String id) {
    final repository = ref.read(goalsRepositoryProvider);
    return _run(() => repository.deleteGoal(id));
  }

  /// A deposit, or a withdrawal when [amount] is negative.
  Future<bool> addContribution({
    required String goalId,
    required double amount,
    String? note,
  }) async {
    final repository = ref.read(goalsRepositoryProvider);
    final review = ref.read(reviewServiceProvider);
    final wasReached = repository.getById(goalId)?.isReached ?? true;
    final contribution = GoalContribution(
      id: ref.read(idGeneratorProvider)(),
      goalId: goalId,
      amount: amount,
      date: clock.now(),
      note: (note?.isEmpty ?? true) ? null : note,
    );
    final saved = await _run(() => repository.addContribution(contribution));
    // The goal just reached: a good moment to (maybe) ask for a review.
    if (saved &&
        !wasReached &&
        (repository.getById(goalId)?.isReached ?? false)) {
      unawaited(review?.onPositiveMoment());
    }
    return saved;
  }

  Future<bool> deleteContribution(String id) {
    final repository = ref.read(goalsRepositoryProvider);
    return _run(() => repository.deleteContribution(id));
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
