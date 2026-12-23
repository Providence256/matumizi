import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/presentation/add_budget_screen.dart';
import 'package:matumizi/src/features/budget/presentation/budgets_screen.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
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
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => usd;
}

/// Keeps budgets in memory instead of Hive.
class FakeBudgetRepository implements BudgetRepository {
  final saved = <Budget>[];

  @override
  Future<void> save(Budget budget) async {
    saved.removeWhere((b) => b.id == budget.id);
    saved.add(budget);
  }

  @override
  Future<void> delete(String id) async => saved.removeWhere((b) => b.id == id);

  @override
  List<Budget> getAll() => saved;

  @override
  Stream<List<Budget>> watchAll() => Stream.value(saved);
}

const food = Category(
  id: 'food',
  title: 'Food',
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);
const coffee = Category(
  id: 'coffee',
  title: 'Coffee',
  iconName: AppAssets.coffee,
  iconColor: Colors.brown,
  categoryType: TransactionType.expense,
);

Budget budget(
  String name,
  double amount, {
  BudgetPeriod period = BudgetPeriod.monthly,
  List<String> categoryIds = const [],
}) => Budget(
  id: name,
  name: name,
  amount: amount,
  currency: usd,
  period: period,
  categoryIds: categoryIds,
  createdAt: DateTime(2026),
);

Transaction expense(double amount, String categoryId) => Transaction(
  id: '$categoryId$amount',
  categoryId: categoryId,
  type: TransactionType.expense,
  date: DateTime.now(),
  accountId: 'acc',
  accountCurrency: usd,
  amountInAccountCurr: amount,
);

Widget app({
  required Widget home,
  List<Budget> budgets = const [],
  List<Transaction> transactions = const [],
  BudgetRepository? repository,
}) {
  // A router so the screens' context.pop() calls work.
  // Nested so the screen sits on top of a page it can pop back to.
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
      if (repository != null)
        budgetRepositoryProvider.overrideWithValue(repository),
      budgetListProvider.overrideWith((ref) => Stream.value(budgets)),
      transactionListProvider.overrideWith((ref) => Stream.value(transactions)),
      categoriesListProvider.overrideWith(
        (ref) => Stream.value(const [food, coffee]),
      ),
      exchangeRatesProvider.overrideWith(
        (ref, base) async => ExchangeRates(
          base: 'USD',
          rates: {'USD': 1},
          nextUpdateUnix: 4102444800,
        ),
      ),
    ],
    // Same wrapper as main.dart, needed by the screens' toasts.
    child: ToastificationWrapper(
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
}

void main() {
  testWidgets('empty state invites to create a budget', (tester) async {
    await tester.pumpWidget(app(home: const BudgetsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No budgets yet'), findsOneWidget);
    expect(find.text('Create a budget'), findsOneWidget);
  });

  testWidgets('cards show spent, limit and status', (tester) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      app(
        home: const BudgetsScreen(),
        budgets: [
          budget('Monthly spending', 1000),
          budget('Coffee', 20, categoryIds: ['coffee']),
          budget(
            'Daily food',
            50,
            period: BudgetPeriod.daily,
            categoryIds: ['food'],
          ),
        ],
        transactions: [expense(30, 'coffee'), expense(45, 'food')],
      ),
    );
    await tester.pumpAndSettle();

    // A RenderFlex overflow on a small phone would be reported here.
    expect(tester.takeException(), isNull);

    // All expenses: 30 + 45.
    expect(find.text('\$ 75.00'), findsOneWidget);
    // Coffee only, 30 of 20 -> exceeded by 10.
    expect(find.text('Over budget by \$ 10.00'), findsOneWidget);
    // Daily: 45 of 50 = 90% -> warning.
    expect(find.text('\$ 5.00 left today'), findsOneWidget);
    expect(find.text('1 on track'), findsOneWidget);
    expect(find.text('1 near limit'), findsOneWidget);
    expect(find.text('1 over budget'), findsOneWidget);
  });

  testWidgets('creates a budget for chosen categories', (tester) async {
    final repository = FakeBudgetRepository();
    await tester.pumpWidget(
      app(home: const AddBudgetScreen(), repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Treats');
    await tester.enterText(find.byType(TextFormField), '120');
    await tester.tap(find.text('Weekly'));
    await tester.ensureVisible(find.text('Coffee'));
    await tester.tap(find.text('Coffee'));
    await tester.pump();

    await tester.tap(find.text('Create budget'));
    await tester.pumpAndSettle();

    expect(repository.saved, hasLength(1));
    final saved = repository.saved.single;
    expect(saved.name, 'Treats');
    expect(saved.amount, 120);
    expect(saved.currency, usd);
    expect(saved.period, BudgetPeriod.weekly);
    expect(saved.categoryIds, ['coffee']);
    // Back on the previous page after saving.
    expect(find.byType(AddBudgetScreen), findsNothing);
    // Let the success toast's timer finish.
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('shows the validation error and does not save', (tester) async {
    final repository = FakeBudgetRepository();
    await tester.pumpWidget(
      app(home: const AddBudgetScreen(), repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create budget'));
    // The toast is inserted asynchronously, then slides in.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Please give the budget a name'), findsOneWidget);
    expect(repository.saved, isEmpty);
    // Let the error toast's timer finish.
    await tester.pump(const Duration(seconds: 6));
  });
}
