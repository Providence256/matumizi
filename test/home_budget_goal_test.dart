import 'dart:typed_data';

import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/home/presentation/home_screen.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'helpers/home_overrides.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => eur;
}

void main() {
  late Box<String> preferences;

  setUp(() async {
    preferences = await Hive.openBox<String>(
      'p${DateTime.now().microsecondsSinceEpoch}',
      bytes: Uint8List(0),
    );
    Intl.defaultLocale = 'fr';
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await preferences.close();
  });

  final now = DateTime.now();

  Widget app({
    List<Budget> budgets = const [],
    List<GoalProgress> goals = const [],
  }) => ProviderScope(
    overrides: [
      ...homeOverrides(preferences, budgets: false, goals: false),
      budgetListProvider.overrideWith((ref) => Stream.value(budgets)),
      goalsProvider.overrideWith((ref) => Stream.value(goals)),
      dataStoreProvider.overrideWithValue(FakeDataStore()),
      totalBalanceProvider.overrideWithValue(2450),
      categoriesListProvider.overrideWith((ref) => Stream.value(const [])),
      transactionListProvider.overrideWith(
        (ref) => Stream.value([
          Transaction(
            id: 't',
            categoryId: 'food',
            type: TransactionType.expense,
            date: DateTime(now.year, now.month, now.day),
            accountId: 'main',
            accountCurrency: eur,
            amountInAccountCurr: 1200,
          ),
        ]),
      ),
      exchangeRatesProvider.overrideWith(
        (ref, base) async => ExchangeRates(
          base: 'EUR',
          rates: {'EUR': 1},
          nextUpdateUnix: 4102444800,
        ),
      ),
    ],
    child: const MaterialApp(
      locale: Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeScreen(),
    ),
  );

  setSmallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'adds up the monthly budgets and shows the closest savings goal',
    (tester) async {
      setSmallScreen(tester);
      final trip = SavingsGoal(
        id: 'trip',
        name: 'Vacances au Japon',
        target: 4000,
        currency: eur,
        color: Colors.teal,
        createdAt: DateTime(2026),
      );
      await tester.pumpWidget(
        app(
          budgets: [
            Budget(
              id: 'b',
              name: 'Tout',
              amount: 2000,
              currency: eur,
              period: BudgetPeriod.monthly,
              categoryIds: const [],
              createdAt: DateTime(2026),
            ),
            Budget(
              id: 'food',
              name: 'Courses',
              amount: 500,
              currency: eur,
              period: BudgetPeriod.monthly,
              categoryIds: const ['food'],
              createdAt: DateTime(2026),
            ),
            // Not monthly: left out of the month's budget.
            Budget(
              id: 'week',
              name: 'Sorties',
              amount: 100,
              currency: eur,
              period: BudgetPeriod.weekly,
              categoryIds: const [],
              createdAt: DateTime(2026),
            ),
          ],
          goals: [
            GoalProgress(trip, [
              GoalContribution(
                id: 'c',
                goalId: 'trip',
                amount: 1080,
                date: now,
              ),
            ]),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Budget du mois'), findsOneWidget);
      expect(find.textContaining('dépensés sur'), findsOneWidget);
      // The overall budget only (1 200 of 2 000): the "Courses" one is
      // already inside it.
      expect(find.text('60%'), findsOneWidget);
      expect(find.text("Objectif d'épargne"), findsOneWidget);
      expect(find.text('Vacances au Japon'), findsOneWidget);
      expect(find.text('27%'), findsOneWidget);
    },
  );

  testWidgets('invites to create a budget and a goal when there is none', (
    tester,
  ) async {
    setSmallScreen(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Créer un budget'), findsOneWidget);
    expect(find.text('Créer un objectif'), findsOneWidget);
  });

  testWidgets('without an overall budget, adds up the category budgets', (
    tester,
  ) async {
    setSmallScreen(tester);
    Budget budget(String id, double amount, String category) => Budget(
      id: id,
      name: id,
      amount: amount,
      currency: eur,
      period: BudgetPeriod.monthly,
      categoryIds: [category],
      createdAt: DateTime(2026),
    );
    await tester.pumpWidget(
      app(budgets: [budget('food', 500, 'food'), budget('car', 300, 'car')]),
    );
    await tester.pumpAndSettle();

    // 1 200 spent on food, nothing on the car: 1 200 of 800.
    expect(find.text('150%'), findsOneWidget);
  });
}
