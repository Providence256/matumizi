import 'dart:typed_data';

import 'package:matumizi/src/common_widgets/segmented_pill.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/home/presentation/home_screen.dart';
import 'package:matumizi/src/features/home/presentation/widgets/transaction_tile.dart';
import 'package:matumizi/src/features/overview/presentation/overview_screen.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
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
          nextUpdateUnix: 4102444800,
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

    final expensesTab = find.descendant(
      of: find.byType(SegmentedPill<int>),
      matching: find.text('Expenses'),
    );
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

    final previousButton = find.widgetWithIcon(
      IconButton,
      Iconsax.arrow_left_2,
    );
    final nextButton = find.widgetWithIcon(IconButton, Iconsax.arrow_right_3);
    expect(tester.widget<IconButton>(nextButton).onPressed, isNull);

    await tester.tap(previousButton);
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

  testWidgets('home lists the 5 latest transactions of this month only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final now = DateTime.now();
    final lastMonth = Transaction(
      id: 'old',
      categoryId: 'food',
      type: TransactionType.expense,
      date: DateTime(now.year, now.month - 1, 15),
      accountId: 'acc',
      accountCurrency: usd,
      amountInAccountCurr: 999,
    );

    await tester.pumpWidget(
      app(
        home: const HomeScreen(),
        transactions: [
          // Newest first, as the repository gives them.
          for (var i = 7; i >= 1; i--)
            tx(i, 10.0 + i, TransactionType.expense, 'food'),
          lastMonth,
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TransactionTile), findsNWidgets(5));
    expect(find.text('- \$ 17.00'), findsOneWidget); // the latest
    expect(find.text('- \$ 13.00'), findsOneWidget); // the 5th
    expect(find.text('- \$ 12.00'), findsNothing);
    expect(find.text('- \$ 999.00'), findsNothing); // last month
  });
}
