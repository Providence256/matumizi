import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/home/presentation/widgets/transaction_tile.dart';
import 'package:matumizi/src/features/transaction/presentation/all_transactions_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/grouped_transaction_list.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_filter_sheet.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:toastification/toastification.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => usd;
}

/// Only what AccountController reads; anything else fails loudly.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository(this.accounts);

  final List<Account> accounts;

  @override
  List<Account> getAll() => accounts;

  @override
  Stream<List<Account>> watchAll() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final mainAccount = Account(
  id: 'main',
  name: 'Main',
  currency: usd,
  iconName: AppAssets.moneyBag,
  iconColor: Colors.blue,
);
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
  String id,
  DateTime date,
  double amount,
  TransactionType type,
  String categoryId, {
  String? comment,
}) => Transaction(
  id: id,
  categoryId: categoryId,
  type: type,
  date: date,
  accountId: 'main',
  accountCurrency: usd,
  amountInAccountCurr: amount,
  comment: comment,
);

Widget app(List<Transaction> transactions) => ProviderScope(
  overrides: [
    dataStoreProvider.overrideWithValue(FakeDataStore()),
    // The accounts list follows the app's language (default account name).
    appLocalizationsProvider.overrideWithValue(
      lookupAppLocalizations(const Locale('en')),
    ),
    accountsRepositoryProvider.overrideWithValue(
      FakeAccountRepository([mainAccount]),
    ),
    transactionListProvider.overrideWith((ref) => Stream.value(transactions)),
    categoriesListProvider.overrideWith(
      (ref) => Stream.value(const [food, salary]),
    ),
    exchangeRatesProvider.overrideWith(
      (ref, base) async => ExchangeRates(
        base: 'USD',
        rates: {'USD': 1},
        nextUpdateUnix: 4102444800,
      ),
    ),
  ],
  // Like main.dart: the export shows toasts.
  child: const ToastificationWrapper(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AllTransactionsScreen(),
    ),
  ),
);

/// The transaction rows on screen.
Finder rows() => find.byType(TransactionTile);

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 9);
  final yesterday = DateTime(now.year, now.month, now.day - 1, 9);

  final transactions = [
    tx('1', today, 12.5, TransactionType.expense, 'food', comment: 'Pizza'),
    tx('2', yesterday, 2000, TransactionType.income, 'salary'),
    tx('3', yesterday, 30, TransactionType.expense, 'food', comment: 'Sushi'),
  ];

  testWidgets('groups by day, without a totals line', (tester) async {
    await tester.pumpWidget(app(transactions));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    // One card per day, the rows inside.
    expect(find.byType(DaySection), findsNWidgets(2));
    expect(rows(), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byType(DaySection).last,
        matching: find.byType(TransactionTile),
      ),
      findsNWidgets(2),
    );
    // No count, no income and expense totals.
    expect(find.text('3 transactions'), findsNothing);
    expect(find.text('+\$ 2,000.00'), findsNothing);
    expect(find.text('-\$ 42.50'), findsNothing);
  });

  testWidgets('search narrows the list', (tester) async {
    await tester.pumpWidget(app(transactions));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'sushi');
    await tester.pumpAndSettle();

    expect(rows(), findsOneWidget);
    expect(find.text('Today'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing like this');
    await tester.pumpAndSettle();
    expect(find.text('No transactions match your search'), findsOneWidget);
  });

  testWidgets('type filter from the bottom sheet', (tester) async {
    await tester.pumpWidget(app(transactions));
    await tester.pumpAndSettle();

    await tester.tap(find.text('All types'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Income').last);
    await tester.pumpAndSettle();

    expect(rows(), findsOneWidget);
    expect(find.text('Clear all'), findsOneWidget);

    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(rows(), findsNWidgets(3));
    expect(find.text('Clear all'), findsNothing);
  });

  testWidgets('categories sheet: grouped by kind, several picks', (
    tester,
  ) async {
    await tester.pumpWidget(app(transactions));
    await tester.pumpAndSettle();

    final chip = find.text('Categories');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    // Both kinds, each under its title.
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(MultiPickSheet),
        matching: find.text('Food'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget); // the count by the title

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(rows(), findsNWidgets(2));
    expect(find.text('Categories (1)'), findsOneWidget);
  });

  testWidgets('fits a small phone screen', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app(transactions));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('export with nothing to export says so', (tester) async {
    await tester.pumpWidget(app(transactions));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'nothing like this');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Export'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Nothing to export'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
