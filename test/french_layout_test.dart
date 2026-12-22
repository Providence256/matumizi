import 'dart:typed_data';

import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/presentation/budgets_screen.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/home/presentation/home_screen.dart';
import 'package:matumizi/src/features/overview/presentation/overview_screen.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/recurring/presentation/edit_recurring_screen.dart';
import 'package:matumizi/src/features/recurring/presentation/recurring_screen.dart';
import 'package:matumizi/src/features/reminder/data/reminder_repository.dart';
import 'package:matumizi/src/features/reminder/presentation/reminder_screen.dart';
import 'package:matumizi/src/features/settings/presentation/appearance_screen.dart';
import 'package:matumizi/src/features/settings/presentation/settings_screen.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/presentation/all_transactions_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/settings/data/notification_settings_repository.dart';
import 'package:matumizi/src/features/settings/data/app_preferences_repository.dart';
import 'package:matumizi/src/features/reminder/data/daily_reminder_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'helpers/home_overrides.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => eur;
}

class FakeAccountRepository implements AccountRepository {
  @override
  List<Account> getAll() => [
    Account(
      id: 'main',
      name: 'Compte principal',
      currency: eur,
      balance: 123456.78,
      iconName: AppAssets.moneyBag,
      iconColor: Colors.blue,
    ),
  ];

  @override
  Stream<List<Account>> watchAll() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const food = Category(
  id: 'food',
  title: 'Gâteaux & douceurs',
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);

final rent = RecurringTransaction(
  id: 'rent',
  type: TransactionType.expense,
  amountInAccountCurr: 123456.78,
  accountId: 'main',
  accountCurrency: eur,
  categoryId: 'food',
  comment: 'Loyer de l\'appartement du centre-ville',
  frequency: RecurrenceFrequency.weekly,
  interval: 2,
  startDate: DateTime(2026, 1, 31),
);

/// French is longer than English: every main screen, in French, on a small
/// phone, with large amounts, must lay out without overflowing.
void main() {
  late Box<bool> flags;
  late Box<String> preferences;

  setUp(() async {
    final id = DateTime.now().microsecondsSinceEpoch;
    flags = await Hive.openBox<bool>('f$id', bytes: Uint8List(0));
    preferences = await Hive.openBox<String>('p$id', bytes: Uint8List(0));
    // MyApp sets this from the chosen language.
    Intl.defaultLocale = 'fr';
  });

  tearDown(() async {
    Intl.defaultLocale = null;
    await flags.close();
    await preferences.close();
  });

  final now = DateTime.now();
  final transactions = [
    for (var i = 0; i < 3; i++)
      Transaction(
        id: '$i',
        categoryId: 'food',
        type: i == 0 ? TransactionType.income : TransactionType.expense,
        date: DateTime(now.year, now.month, now.day, 9 - i),
        accountId: 'main',
        accountCurrency: eur,
        amountInAccountCurr: 98765.43,
      ),
  ];

  Widget app(Widget screen) => ProviderScope(
    overrides: [
      ...homeOverrides(preferences, budgets: false, recurring: false),
      dataStoreProvider.overrideWithValue(FakeDataStore()),
      accountsRepositoryProvider.overrideWithValue(FakeAccountRepository()),
      totalBalanceProvider.overrideWithValue(9876543.21),
      transactionListProvider.overrideWith((ref) => Stream.value(transactions)),
      categoriesListProvider.overrideWith((ref) => Stream.value(const [food])),
      budgetListProvider.overrideWith(
        (ref) => Stream.value([
          Budget(
            id: 'b',
            name: 'Sorties du week-end avec les amis',
            amount: 150000,
            currency: eur,
            period: BudgetPeriod.weekly,
            categoryIds: const ['food'],
            createdAt: DateTime(2026),
          ),
        ]),
      ),
      reminderListProvider.overrideWith((ref) => Stream.value(const [])),
      recurringListProvider.overrideWith((ref) => Stream.value([rent])),
      exchangeRatesProvider.overrideWith(
        (ref, base) async => ExchangeRates(
          base: 'EUR',
          rates: {'EUR': 1},
          nextUpdateUnix: 4102444800,
        ),
      ),
      notificationSettingsRepositoryProvider.overrideWithValue(
        NotificationSettingsRepository(flags),
      ),
      appPreferencesRepositoryProvider.overrideWithValue(
        AppPreferencesRepository(preferences),
      ),
      dailyReminderSettingsRepositoryProvider.overrideWithValue(
        DailyReminderSettingsRepository(preferences),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );

  final screens = <String, Widget>{
    // Home greets the user (nobody signed in here) instead of a title.
    'Bonjour': const HomeScreen(),
    'Aperçu': const OverviewScreen(),
    'Budgets': const BudgetsScreen(),
    'Transactions': const AllTransactionsScreen(),
    'Rappels': const ReminderScreen(),
    'Paramètres': const SettingsScreen(),
    'Apparence': const AppearanceScreen(),
    'Transactions récurrentes': const RecurringScreen(),
    'Transaction récurrente': EditRecurringScreen(series: rent),
  };

  for (final MapEntry(key: title, value: screen) in screens.entries) {
    testWidgets('$title fits 360 px in French', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app(screen));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(title), findsWidgets);
    });
  }
}
