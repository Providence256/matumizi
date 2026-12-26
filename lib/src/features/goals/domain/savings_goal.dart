import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';

/// Money set aside for something: holidays, a new phone, an emergency fund.
/// A virtual envelope: account balances don't change.
class SavingsGoal {
  SavingsGoal({
    required this.id,
    required this.name,
    required this.target,
    required this.currency,
    this.deadline,
    required this.color,
    required this.createdAt,
  });

  final String id;
  final String name;
  final double target;
  final Currency currency;

  /// Date to reach the target by, if any.
  final DateTime? deadline;
  final Color color;
  final DateTime createdAt;

  SavingsGoal copyWith({
    String? name,
    double? target,
    Currency? currency,
    DateTime? Function()? deadline,
    Color? color,
  }) {
    return SavingsGoal(
      id: id,
      name: name ?? this.name,
      target: target ?? this.target,
      currency: currency ?? this.currency,
      // A function so the deadline can be removed (set to null).
      deadline: deadline != null ? deadline() : this.deadline,
      color: color ?? this.color,
      createdAt: createdAt,
    );
  }
}

/// Money put into a goal (positive) or taken out (negative). Kept as
/// separate records rather than a running total, so contributions made on
/// two phones at once both survive the sync.
class GoalContribution {
  GoalContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.date,
    this.note,
  });

  final String id;
  final String goalId;
  final double amount;
  final DateTime date;
  final String? note;
}

/// A goal and where it stands.
class GoalProgress {
  GoalProgress(this.goal, Iterable<GoalContribution> contributions)
    : contributions = [
        for (final c in contributions)
          if (c.goalId == goal.id) c,
      ]..sort((a, b) => b.date.compareTo(a.date)),
      saved = _round(
        contributions
            .where((c) => c.goalId == goal.id)
            .fold<double>(0, (sum, c) => sum + c.amount),
      );

  final SavingsGoal goal;

  /// Newest first.
  final List<GoalContribution> contributions;
  final double saved;

  double get remaining => goal.target - saved < 0 ? 0 : goal.target - saved;

  /// 0..1 for the progress bar (capped: saving more than the target is
  /// still a full bar).
  double get ratio => goal.target <= 0 ? 0 : (saved / goal.target).clamp(0, 1);

  bool get isReached => saved >= goal.target;

  /// Months from [now] to the deadline, the current one included.
  int? monthsLeft(DateTime now) {
    final deadline = goal.deadline;
    if (deadline == null) return null;
    return (deadline.year - now.year) * 12 + deadline.month - now.month + 1;
  }

  bool isOverdue(DateTime now) {
    final deadline = goal.deadline;
    if (deadline == null || isReached) return false;
    return DateTime(now.year, now.month, now.day).isAfter(deadline);
  }

  /// What to set aside each month to make it on time; null without deadline,
  /// once reached or once overdue.
  double? monthlyNeeded(DateTime now) {
    final months = monthsLeft(now);
    if (months == null || isReached || isOverdue(now)) return null;
    return _round(remaining / (months < 1 ? 1 : months));
  }

  static double _round(double value) => (value * 100).roundToDouble() / 100;
}
