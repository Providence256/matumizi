import 'package:matumizi/src/features/home/data/amounts_visibility_repository.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/debts/data/debts_repository.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:hive/hive.dart';

/// No Firebase in tests: nobody signed in for the Home header.
class SignedOutAuth implements AuthRepository {
  @override
  AppUser? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// What the Home dashboard needs besides the transactions: the user (none,
/// so no photo to load), the "hide amounts" preference, and nothing set up
/// for the "at a glance" cards.
/// [budgets] / [recurring] / [goals]: false when the test provides its own.
List<Override> homeOverrides(
  Box<String> preferences, {
  bool budgets = true,
  bool recurring = true,
  bool goals = true,
}) => [
  if (budgets) budgetListProvider.overrideWith((ref) => Stream.value(const [])),
  if (recurring)
    recurringListProvider.overrideWith((ref) => Stream.value(const [])),
  if (goals) goalsProvider.overrideWith((ref) => Stream.value(const [])),
  debtsProvider.overrideWith((ref) => Stream.value(const [])),
  authRepositoryProvider.overrideWithValue(SignedOutAuth()),
  currentUserProvider.overrideWith((ref) => Stream.value(null)),
  amountsVisibilityRepositoryProvider.overrideWithValue(
    AmountsVisibilityRepository(preferences),
  ),
];
