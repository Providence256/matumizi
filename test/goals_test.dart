import 'dart:typed_data';

import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/features/sync/data/planning_codecs.dart';
import 'package:matumizi/src/features/budget/presentation/budgets_screen.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/goals/presentation/add_goal_screen.dart';
import 'package:matumizi/src/features/goals/presentation/widgets/goal_deadline_picker.dart';
import 'package:matumizi/src/features/goals/presentation/goal_details_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

import 'helpers/hive_adapters.dart';
import 'helpers/l10n.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => usd;
}

SavingsGoal goal({
  String id = 'trip',
  double target = 1000,
  DateTime? deadline,
}) => SavingsGoal(
  id: id,
  name: 'Trip to Japan',
  target: target,
  currency: usd,
  deadline: deadline,
  color: Colors.teal,
  createdAt: DateTime(2026, 1, 1),
);

GoalContribution move(String id, double amount, {String goalId = 'trip'}) =>
    GoalContribution(
      id: id,
      goalId: goalId,
      amount: amount,
      date: DateTime(2026, 10, int.parse(id.substring(1))),
    );

void main() {
  final now = DateTime(2026, 10, 21);

  group('GoalProgress', () {
    test('adds deposits, subtracts withdrawals, ignores other goals', () {
      final progress = GoalProgress(goal(deadline: DateTime(2027, 3, 31)), [
        move('c1', 300),
        move('c2', 200),
        move('c3', -100),
        move('c4', 999, goalId: 'car'),
      ]);

      expect(progress.saved, 400);
      expect(progress.remaining, 600);
      expect(progress.ratio, 0.4);
      expect(progress.contributions.map((c) => c.id), ['c3', 'c2', 'c1']);
      // October to March, both included.
      expect(progress.monthsLeft(now), 6);
      expect(progress.monthlyNeeded(now), 100);
      expect(progress.isOverdue(now), isFalse);
    });

    test('reached, overdue, no deadline', () {
      final reached = GoalProgress(goal(), [move('c1', 1200)]);
      expect(reached.isReached, isTrue);
      expect(reached.ratio, 1);
      expect(reached.remaining, 0);
      expect(reached.monthlyNeeded(now), isNull);

      final late = GoalProgress(goal(deadline: DateTime(2026, 10, 1)), [
        move('c1', 10),
      ]);
      expect(late.isOverdue(now), isTrue);
      expect(late.monthlyNeeded(now), isNull);

      final open = GoalProgress(goal(), const []);
      expect(open.monthsLeft(now), isNull);
      expect(open.monthlyNeeded(now), isNull);

      // Deadline this month: the whole rest is due now.
      final soon = GoalProgress(goal(deadline: DateTime(2026, 10, 31)), [
        move('c1', 250),
      ]);
      expect(soon.monthlyNeeded(now), 750);
    });
  });

  group('GoalsRepository', () {
    late Box<SavingsGoal> goals;
    late Box<GoalContribution> contributions;
    late GoalsRepository repository;

    setUpAll(registerAdapters);

    setUp(() async {
      final id = DateTime.now().microsecondsSinceEpoch;
      goals = await Hive.openBox('g$id', bytes: Uint8List(0));
      contributions = await Hive.openBox('c$id', bytes: Uint8List(0));
      repository = GoalsRepository(goals, contributions);
    });

    tearDown(() async {
      await goals.close();
      await contributions.close();
    });

    test('edits in place and deletes a goal with its history', () async {
      await repository.saveGoal(goal());
      await repository.saveGoal(goal(id: 'car'));
      await repository.addContribution(move('c1', 300));
      await repository.addContribution(move('c2', 50, goalId: 'car'));

      await repository.saveGoal(goal().copyWith(name: 'Japan', target: 2000));
      expect(goals.length, 2);
      expect(repository.getById('trip')!.goal.name, 'Japan');
      expect(repository.getById('trip')!.saved, 300);

      await repository.deleteGoal('trip');
      expect(repository.getById('trip'), isNull);
      expect(contributions.values.map((c) => c.id), ['c2']);

      await repository.deleteContribution('c2');
      expect(repository.getById('car')!.saved, 0);
    });

    test('removing the deadline', () {
      final dated = goal(deadline: DateTime(2027));
      expect(dated.copyWith(name: 'x').deadline, DateTime(2027));
      expect(dated.copyWith(deadline: () => null).deadline, isNull);
    });
  });

  test('goals survive the trip to the cloud', () {
    void roundTrip<T>(SyncCodec<T> codec, T value) {
      final json = canonicalJson(codec.encode(value));
      expect(
        canonicalJson(codec.encode(codec.decode(codec.encode(value)))),
        json,
      );
    }

    roundTrip(goalCodec, goal());
    roundTrip(goalCodec, goal(deadline: DateTime(2027, 6, 30)));
    roundTrip(goalContributionCodec, move('c1', -12.5));
    roundTrip(
      goalContributionCodec,
      GoalContribution(
        id: 'n',
        goalId: 'trip',
        amount: 40,
        date: DateTime(2026, 10, 2, 9),
        note: 'birthday money',
      ),
    );
  });

  group('screens', () {
    late Box<SavingsGoal> goals;
    late Box<GoalContribution> contributions;
    late GoalsRepository repository;

    setUpAll(registerAdapters);

    setUp(() async {
      final id = DateTime.now().microsecondsSinceEpoch;
      goals = await Hive.openBox('sg$id', bytes: Uint8List(0));
      contributions = await Hive.openBox('sc$id', bytes: Uint8List(0));
      repository = GoalsRepository(goals, contributions);
    });

    tearDown(() async {
      await goals.close();
      await contributions.close();
    });

    Widget app(Widget home, {Locale? locale}) {
      final router = GoRouter(
        initialLocation: '/screen',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(),
            routes: [GoRoute(path: 'screen', builder: (_, _) => home)],
          ),
        ],
      );
      return ProviderScope(
        overrides: [
          dataStoreProvider.overrideWithValue(FakeDataStore()),
          goalsRepositoryProvider.overrideWithValue(repository),
        ],
        child: ToastificationWrapper(
          child: MaterialApp.router(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
    }

    Future<void> settle(WidgetTester tester) async {
      // Toasts and Hive streams: a few real frames.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('creates a goal, with validation', (tester) async {
      await tester.pumpWidget(app(const AddGoalScreen()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(en.createAGoal).last);
      await tester.tap(find.text(en.createAGoal).last);
      await tester.pump();
      expect(find.text(en.errorNameRequired), findsOneWidget);
      expect(goals.isEmpty, isTrue);

      await tester.enterText(find.byType(TextField).at(0), 'New bike');
      await tester.enterText(find.byType(TextField).at(1), '850');
      await tester.tap(find.text(en.createAGoal).last);
      await settle(tester);

      final saved = goals.values.single;
      expect(saved.name, 'New bike');
      expect(saved.target, 850);
      expect(saved.currency, usd);
      expect(saved.deadline, isNull);
      // Lets the "Goal saved" toast close.
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('sets a deadline from a shortcut, with the monthly effort', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const AddGoalScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'New bike');
      await tester.enterText(find.byType(TextField).at(1), '1200');
      await tester.tap(find.text(en.yearsCount(2)));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final expected = GoalDeadlinePicker.inMonths(
        24,
        DateTime(now.year, now.month, now.day),
      );
      expect(
        find.text(en.deadlineOn(DateFormat.yMMMd().format(expected))),
        findsOneWidget,
      );
      expect(find.textContaining('/month until'), findsOneWidget);

      await tester.tap(find.text(en.createAGoal).last);
      await settle(tester);
      expect(goals.values.single.deadline, expected);

      // Lets the "Goal saved" toast close.
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a deadline shortcut keeps the day, or the month\'s last', (
      tester,
    ) async {
      expect(
        GoalDeadlinePicker.inMonths(1, DateTime(2027, 1, 31)),
        DateTime(2027, 2, 28),
      );
      expect(
        GoalDeadlinePicker.inMonths(12, DateTime(2026, 12, 2)),
        DateTime(2027, 12, 2),
      );
    });

    testWidgets('adds money, refuses to withdraw more than saved', (
      tester,
    ) async {
      await tester.runAsync(() => repository.saveGoal(goal()));
      await tester.pumpWidget(app(const GoalDetailsScreen(goalId: 'trip')));
      await settle(tester);
      expect(find.text(en.noContributions), findsOneWidget);

      await tester.tap(find.text(en.addMoney));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '250');
      await tester.enterText(find.byType(TextField).at(1), 'Bonus');
      await tester.tap(find.text(en.save));
      await settle(tester);

      expect(repository.getById('trip')!.saved, 250);
      expect(find.text('Bonus'), findsOneWidget);

      await tester.tap(find.text(en.withdraw));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '300');
      await tester.tap(find.text(en.save));
      await tester.pump();
      expect(find.text(en.errorWithdrawTooMuch), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), '50,5');
      await tester.tap(find.text(en.save));
      await settle(tester);

      final progress = repository.getById('trip')!;
      expect(progress.saved, 199.5);
      expect(progress.contributions.first.amount, -50.5);
    });

    testWidgets('French, small phone: Wallet tabs and goal details fit', (
      tester,
    ) async {
      Intl.defaultLocale = 'fr';
      addTearDown(() => Intl.defaultLocale = null);
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.runAsync(() async {
        await repository.saveGoal(
          goal(
            target: 12345678,
            deadline: DateTime(2030, 12, 31),
          ).copyWith(name: 'Un appartement au bord de la mer avec terrasse'),
        );
        await repository.addContribution(move('c1', 1234567.89));
      });

      await tester.pumpWidget(
        app(const BudgetsScreen(), locale: const Locale('fr')),
      );
      await settle(tester);
      await tester.tap(find.text(fr.goalsTab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text('Un appartement au bord de la mer avec terrasse'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        app(
          const GoalDetailsScreen(goalId: 'trip'),
          locale: const Locale('fr'),
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(fr.addMoney), findsOneWidget);
    });
  });
}
