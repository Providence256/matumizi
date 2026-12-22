import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/overview/domain/month_summary.dart';
import 'package:matumizi/src/features/overview/domain/reports.dart';
import 'package:matumizi/src/features/overview/presentation/overview_screen.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => usd;
}

Transaction tx(DateTime date, double amount, TransactionType type) =>
    Transaction(
      id: '$date$amount$type',
      categoryId: type == TransactionType.expense ? 'food' : 'salary',
      type: type,
      date: date,
      accountId: 'main',
      accountCurrency: usd,
      amountInAccountCurr: amount,
    );

MonthSummary month(DateTime m, {double income = 0, double expense = 0}) =>
    MonthSummary.compute(
      month: m,
      toDefaultCurrency: (t) => t.amountInAccountCurr,
      transactions: [
        if (income > 0)
          tx(DateTime(m.year, m.month, 2), income, TransactionType.income),
        if (expense > 0)
          tx(DateTime(m.year, m.month, 3), expense, TransactionType.expense),
      ],
    );

void main() {
  group('calculations', () {
    test('change in percent, none without a previous month', () {
      expect(percentChange(1200, 1000), closeTo(20, 1e-9));
      expect(percentChange(800, 1000), closeTo(-20, 1e-9));
      expect(percentChange(500, 0), isNull);
    });

    test('savings rate', () {
      expect(savingsRate(income: 2000, expense: 1500), closeTo(25, 1e-9));
      expect(savingsRate(income: 1000, expense: 1500), closeTo(-50, 1e-9));
      expect(savingsRate(income: 0, expense: 100), isNull);
    });

    test('average spending ignores months before the app was used', () {
      final months = [
        month(DateTime(2026, 5)),
        month(DateTime(2026, 6)),
        month(DateTime(2026, 7), expense: 300),
        month(DateTime(2026, 8), expense: 500),
      ];
      expect(averageExpense(months), 400);
      expect(averageExpense([month(DateTime(2026, 5))]), 0);
    });

    test('the last 6 months, across a new year', () {
      expect(monthsEndingAt(DateTime(2026, 2)), [
        DateTime(2025, 9),
        DateTime(2025, 10),
        DateTime(2025, 11),
        DateTime(2025, 12),
        DateTime(2026, 1),
        DateTime(2026, 2),
      ]);
    });
  });

  group('Overview screen', () {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);
    final transactions = [
      // Last month: 2000 in, 1000 out.
      tx(
        DateTime(lastMonth.year, lastMonth.month, 5),
        2000,
        TransactionType.income,
      ),
      tx(
        DateTime(lastMonth.year, lastMonth.month, 6),
        1000,
        TransactionType.expense,
      ),
      // This month: 2000 in, 1500 out (+50% spending).
      tx(
        DateTime(thisMonth.year, thisMonth.month, 1),
        2000,
        TransactionType.income,
      ),
      tx(
        DateTime(thisMonth.year, thisMonth.month, 1, 12),
        1500,
        TransactionType.expense,
      ),
    ];

    Widget app(Locale locale) => ProviderScope(
      overrides: [
        dataStoreProvider.overrideWithValue(FakeDataStore()),
        transactionListProvider.overrideWith(
          (ref) => Stream.value(transactions),
        ),
        categoriesListProvider.overrideWith(
          (ref) => Stream.value(const [
            Category(
              id: 'food',
              title: 'Food',
              iconName: AppAssets.food,
              iconColor: Colors.green,
              categoryType: TransactionType.expense,
            ),
          ]),
        ),
        exchangeRatesProvider.overrideWith(
          (ref, base) async => ExchangeRates(
            base: 'USD',
            rates: {'USD': 1},
            nextUpdateUnix: 4102444800,
          ),
        ),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const OverviewScreen(),
      ),
    );

    testWidgets('shows one month, then 3 months as lines from the filter', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Locale('en')));
      await tester.pumpAndSettle();

      // This month only, as bars; no "+50% vs Sep", no 6-month section.
      expect(find.textContaining(' vs '), findsNothing);
      expect(find.text('Last 6 months'), findsNothing);
      expect(find.text('You kept 25% of your income'), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.textContaining('Average spending'), findsNothing);

      await tester.tap(find.byTooltip('Filter charts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3 months'));
      await tester.tap(find.text('Lines'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // closes the sheet
      await tester.pumpAndSettle();

      // Both months added up: 4000 in, 2500 out.
      expect(find.text('\$ 4,000.00'), findsWidgets);
      expect(find.text('\$ 2,500.00'), findsWidgets);
      expect(find.byType(LineChart), findsOneWidget);
      expect(find.byType(BarChart), findsNothing);
      // (1000 + 1500) / 2 active months.
      await tester.scrollUntilVisible(
        find.textContaining('Average spending'),
        300,
      );
      expect(find.text('Average spending: \$ 1,250.00/month'), findsOneWidget);
      await tester.scrollUntilVisible(find.byType(PieChart), 300);
      expect(find.byType(PieChart), findsOneWidget);
    });

    testWidgets('the filter also offers a pie of income against expenses', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Locale('en')));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filter charts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pie'));
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(find.byType(BarChart), findsNothing);
      // This month: 2000 in, 1500 out, 500 left.
      expect(find.text('Net'), findsOneWidget);
      expect(find.text('+\$ 500.00'), findsOneWidget);
    });

    testWidgets('fits a small phone, in French', (tester) async {
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Intl.defaultLocale = 'fr';
      addTearDown(() => Intl.defaultLocale = null);

      await tester.pumpWidget(app(const Locale('fr')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Vous avez gardé 25 % de vos revenus'), findsOneWidget);

      await tester.tap(find.byTooltip('Filtrer les graphiques'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final text in ['1 mois', '3 mois', '6 mois', '12 mois', 'Barres']) {
        expect(find.text(text), findsOneWidget);
      }
      await tester.tap(find.text('12 mois'));
      await tester.tap(find.text('Courbes'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
