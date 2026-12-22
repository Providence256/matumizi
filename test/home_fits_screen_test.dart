import 'dart:io';

import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/home/presentation/home_screen.dart';
import 'package:matumizi/src/features/home/presentation/widgets/transaction_tile.dart';
import 'package:matumizi/src/features/home/presentation/widgets/home_dashboard.dart';
import 'package:matumizi/src/features/home/presentation/widgets/home_header.dart';
import 'package:matumizi/src/features/home/presentation/widgets/balance_hero.dart';
import 'package:matumizi/src/features/home/presentation/widgets/quick_actions.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

const food = Category(
  id: 'food',
  title: 'Food',
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);

/// The real Poppins font, so the heights measured are the ones on a phone.
Future<void> loadPoppins() async {
  final loader = FontLoader('Poppins');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Light']) {
    final bytes = File('assets/fonts/Poppins-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  late Box<String> preferences;

  setUpAll(loadPoppins);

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

  // A common phone (Pixel 6: 411 x 914 dp), status bar and gesture bar
  // included, in French (the longest texts).
  testWidgets('Home shows everything and two recent transactions without '
      'scrolling', (tester) async {
    const ratio = 2.625;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = ratio;
    tester.view.padding = const FakeViewPadding(
      top: 24 * ratio,
      bottom: 24 * ratio,
    );
    tester.view.viewPadding = const FakeViewPadding(
      top: 24 * ratio,
      bottom: 24 * ratio,
    );
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final goal = SavingsGoal(
      id: 'laptop',
      name: 'Nouvel ordinateur',
      target: 1500,
      currency: eur,
      color: Colors.teal,
      createdAt: DateTime(2026),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...homeOverrides(preferences, budgets: false, goals: false),
          budgetListProvider.overrideWith(
            (ref) => Stream.value([
              Budget(
                id: 'b',
                name: 'Courses',
                amount: 2000,
                currency: eur,
                period: BudgetPeriod.monthly,
                categoryIds: const [],
                createdAt: DateTime(2026),
              ),
            ]),
          ),
          goalsProvider.overrideWith(
            (ref) => Stream.value([
              GoalProgress(goal, [
                GoalContribution(
                  id: 'c',
                  goalId: 'laptop',
                  amount: 405,
                  date: now,
                ),
              ]),
            ]),
          ),
          dataStoreProvider.overrideWithValue(FakeDataStore()),
          totalBalanceProvider.overrideWithValue(12450.75),
          categoriesListProvider.overrideWith((ref) => Stream.value([food])),
          transactionListProvider.overrideWith(
            (ref) => Stream.value([
              for (var i = 0; i < 3; i++)
                Transaction(
                  id: '$i',
                  categoryId: 'food',
                  type: TransactionType.expense,
                  date: DateTime(now.year, now.month, now.day, 12 - i),
                  accountId: 'main',
                  accountCurrency: eur,
                  amountInAccountCurr: 412.5,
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
        child: MaterialApp(
          locale: const Locale('fr'),
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // The app's frame: the bottom bar and its centre button.
          home: Scaffold(
            body: const HomeScreen(),
            floatingActionButton: FloatingActionButton(
              shape: const CircleBorder(),
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Accueil',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart),
                  label: 'Aperçu',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.wallet),
                  label: 'Portefeuille',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final barTop = tester.getTopLeft(find.byType(BottomNavigationBar)).dy;
    final tiles = find.byType(TransactionTile);
    for (final f in {
      'header': find.byType(HomeHeader),
      'hero': find.byType(BalanceHero),
      'actions': find.byType(QuickActions),
      'cards': find.byType(BudgetAndGoalCards),
    }.entries) {
      final r = tester.getRect(f.value);
      debugPrint(
        '${f.key}: ${r.top.toStringAsFixed(0)} -> ${r.bottom.toStringAsFixed(0)} (${r.height.toStringAsFixed(0)})',
      );
    }
    debugPrint(
      'tile 2 bottom: ${tester.getRect(tiles.at(1)).bottom}, bar top: $barTop',
    );

    expect(tester.takeException(), isNull);
    expect(tester.getRect(tiles.at(1)).bottom, lessThanOrEqualTo(barTop));
  });
}
