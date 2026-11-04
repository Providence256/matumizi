import 'dart:typed_data';

import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/core/application/exchange_rate_service.dart';
import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/home/presentation/home_screen.dart';
import 'package:expense_tracker/features/overview/presentation/overview_screen.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/models/exchange_rates.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/home_overrides.dart';
import 'package:hive/hive.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

/// Avoids Hive: only the default currency is needed by these screens.
class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => usd;
}

const food = Category(
  id: 'food',
  title: 'Food',
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);
const salary = Category(
  id: 'salary',
  title: 'Salary',
  iconName: AppAssets.shakingHands,
  iconColor: Colors.purple,
  categoryType: TransactionType.income,
);

Transaction tx(
  int day,
  double amount,
  TransactionType type,
  String categoryId, {
  Currency? currency,
}) {
  final now = DateTime.now();
  return Transaction(
    id: '$day-$amount',
    categoryId: categoryId,
    type: type,
    date: DateTime(now.year, now.month, day),
    accountId: 'acc',
    accountCurrency: currency ?? usd,
    amountInAccountCurr: amount,
  );
}

/// In-memory box for the Home "hide amounts" preference.
late Box<String> preferences;

Widget app({
  required List<Transaction> transactions,
  bool ratesFail = false,
  Widget home = const OverviewScreen(),
}) {
  return ProviderScope(
    overrides: [
      ...homeOverrides(preferences),
      dataStoreProvider.overrideWithValue(FakeDataStore()),
      transactionListProvider.overrideWith((ref) => Stream.value(transactions)),
      categoriesListProvider.overrideWith(
        (ref) => Stream.value(const [food, salary]),
      ),
      totalBalanceProvider.overrideWithValue(9876543.21),
      exchangeRatesProvider.overrideWith((ref, base) async {
        if (ratesFail) throw Exception('offline');
        return ExchangeRates(
          base: 'USD',
          rates: {'USD': 1, 'EUR': 0.5},
          nextUpdateUnix: 0,
        );
      }),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void main() {
  setUp(() async {
    preferences = await Hive.openBox<String>(
      'p${DateTime.now().microsecondsSinceEpoch}',
      bytes: Uint8List(0),
    );
  });
  tearDown(() => preferences.close());

  testWidgets('shows real totals and the category breakdown', (tester) async {
    await tester.pumpWidget(
      app(
        transactions: [
          tx(2, 1000, TransactionType.income, 'salary'),
          tx(3, 40, TransactionType.expense, 'food'),
          // 10 EUR at 1 USD = 0.5 EUR -> 20 USD.
          tx(4, 10, TransactionType.expense, 'food', currency: eur),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('\$ 1,000.00'), findsWidgets);
    expect(find.text('\$ 60.00'), findsOneWidget);

    // Income tab is selected first.
    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    final expensesTab = find.widgetWithText(Tab, 'Expenses');
    await tester.ensureVisible(expensesTab);
    await tester.tap(expensesTab);
    await tester.pumpAndSettle();
    expect(find.text('Food'), findsOneWidget);
  });

  testWidgets('warns when foreign amounts cannot be converted', (tester) async {
    await tester.pumpWidget(
      app(
        ratesFail: true,
        transactions: [
          tx(3, 40, TransactionType.expense, 'food'),
          tx(4, 10, TransactionType.expense, 'food', currency: eur),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('\$ 40.00'), findsOneWidget);
    expect(
      find.textContaining('1 transaction in another currency'),
      findsOneWidget,
    );
  });

  testWidgets('fits a small phone screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      app(
        transactions: [
          tx(2, 123456.78, TransactionType.income, 'salary'),
          tx(3, 98765.43, TransactionType.expense, 'food'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // A RenderFlex overflow would be reported here as an exception.
    expect(tester.takeException(), isNull);
  });

  testWidgets('can go back a month but not into the future', (tester) async {
    await tester.pumpWidget(app(transactions: const []));
    await tester.pumpAndSettle();

    final nextButton = find.byType(IconButton).last;
    expect(tester.widget<IconButton>(nextButton).onPressed, isNull);

    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(nextButton).onPressed, isNotNull);
    expect(find.text('No income this month'), findsOneWidget);
  });

  testWidgets('home shows this month\'s totals on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      app(
        home: const HomeScreen(),
        transactions: [
          tx(2, 123456.78, TransactionType.income, 'salary'),
          tx(3, 98765.43, TransactionType.expense, 'food'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('\$ 123,456.78'), findsWidgets);
    expect(find.text('\$ 98,765.43'), findsOneWidget);
  });
}
