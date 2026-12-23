// Theme regression check (plan, task 1.4): every main screen, light and
// dark, compared pixel by pixel with captures taken before the theme was
// moved into ThemeData.
//
//   Baseline: flutter test test_regression --update-goldens
//   Check:    flutter test test_regression
//
// GOLDENS_DIR (environment) sets where the captures go; GOLDENS_DEVICE=ipad
// takes them at iPad size (with --update-goldens, into another GOLDENS_DIR).
// GOLDENS_TEXT_SCALE=2 takes them with the phone's text size at 200 %
// (also into another GOLDENS_DIR).
import 'package:matumizi/src/features/about/data/app_version.dart';
import 'package:matumizi/src/features/about/presentation/about_screen.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/common_widgets/tablet_frame.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/account/presentation/account_screen.dart';
import 'package:matumizi/src/features/account/presentation/add_account_screen.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_screen.dart';
import 'package:matumizi/src/features/authentication/presentation/verify_email_screen.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/presentation/add_budget_screen.dart';
import 'package:matumizi/src/features/budget/presentation/budgets_screen.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/category/presentation/add_category_screen.dart';
import 'package:matumizi/src/features/category/presentation/categories_screen.dart';
import 'package:matumizi/src/features/category/presentation/category_args.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/debts/data/debts_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/debts/presentation/add_debt_screen.dart';
import 'package:matumizi/src/features/debts/presentation/debt_details_screen.dart';
import 'package:matumizi/src/features/debts/presentation/debts_screen.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/goals/presentation/add_goal_screen.dart';
import 'package:matumizi/src/features/goals/presentation/goal_details_screen.dart';
import 'package:matumizi/src/features/home/presentation/home_screen.dart';
import 'package:matumizi/src/features/lock/presentation/lock_screen.dart';
import 'package:matumizi/src/features/lock/presentation/pin_setup_screen.dart';
import 'package:matumizi/src/features/onboarding/presentation/onboarding_screen.dart';
import 'package:matumizi/src/features/overview/presentation/overview_screen.dart';
import 'package:matumizi/src/features/profile/presentation/profile_screen.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/recurring/presentation/edit_recurring_screen.dart';
import 'package:matumizi/src/features/recurring/presentation/recurring_screen.dart';
import 'package:matumizi/src/features/reminder/data/reminder_repository.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/presentation/add_reminder_screen.dart';
import 'package:matumizi/src/features/reminder/presentation/reminder_screen.dart';
import 'package:matumizi/src/features/settings/presentation/appearance_screen.dart';
import 'package:matumizi/src/features/settings/presentation/settings_screen.dart';
import 'package:matumizi/src/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/all_transactions_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_details_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_screen.dart';
import 'package:matumizi/src/features/transfer/data/transfer_repository.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/new_tranfer_screen.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_history_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:toastification/toastification.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
final usd = Currency(code: 'USD', name: 'US Dollar', symbol: r'$');

class FakeAuth implements AuthRepository {
  static const user = AppUser(
    uid: 'u1',
    email: 'amani@example.com',
    displayName: 'Amani',
  );

  @override
  AppUser? get currentUser => user;

  @override
  Stream<AppUser?> authStateChanges() => Stream.value(user);

  @override
  Stream<AppUser?> userChanges() => Stream.value(user);

  /// The verification screen checks every few seconds: never verified here.
  @override
  Future<bool> reloadUser() async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load('Poppins', [
    for (final w in ['Regular', 'Medium', 'Bold', 'Light'])
      'assets/fonts/Poppins-$w.ttf',
  ]);
  final home = Platform.environment['HOME'];
  await load('packages/iconsax/iconsax', [
    '$home/.pub-cache/hosted/pub.dev/iconsax-0.0.8/lib/assets/fonts/iconsax.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  await load('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

final now = DateTime.now();
DateTime day(int daysAgo, [int hour = 10]) =>
    DateTime(now.year, now.month, now.day - daysAgo, hour);

final food = const Category(
  id: 'food',
  title: 'Courses',
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);
final salary = const Category(
  id: 'salary',
  title: 'Salaire',
  iconName: AppAssets.moneyBag,
  iconColor: Colors.purple,
  categoryType: TransactionType.income,
);
final mainAccount = Account(
  id: 'main',
  name: 'Compte courant',
  currency: eur,
  balance: 2450.75,
  iconName: AppAssets.moneyBag,
  iconColor: Colors.blue,
  isDefault: true,
);
final savings = Account(
  id: 'savings',
  name: 'Épargne',
  currency: usd,
  balance: 8200,
  iconName: AppAssets.moneyBag,
  iconColor: Colors.orange,
);
final rent = RecurringTransaction(
  id: 'rent',
  type: TransactionType.expense,
  amountInAccountCurr: 750,
  accountId: 'main',
  accountCurrency: eur,
  categoryId: 'food',
  comment: 'Loyer',
  frequency: RecurrenceFrequency.monthly,
  interval: 1,
  startDate: DateTime(2026, 1, 5),
  nextDate: DateTime(now.year, now.month + 1, 5),
);
final transfer = Transfer(
  id: 'tr1',
  fromAccountId: 'main',
  toAccountId: 'savings',
  fromCurrency: eur,
  toCurrency: usd,
  amountFrom: 200,
  amountTo: 216,
  date: day(2),
  comment: 'Épargne du mois',
);
final reminder = Reminder(
  id: 'rem1',
  name: 'Payer la facture d\'eau',
  option: FrequencyOptions.once,
  date: day(-3),
  time: const TimeOfDay(hour: 9, minute: 30),
  comment: 'Avant le 15',
  isActive: true,
);
final budget = Budget(
  id: 'b1',
  name: 'Courses du mois',
  amount: 400,
  currency: eur,
  period: BudgetPeriod.monthly,
  categoryIds: const ['food'],
  createdAt: DateTime(2026),
);
final goal = SavingsGoal(
  id: 'g1',
  name: 'Vacances',
  target: 1500,
  currency: eur,
  deadline: DateTime(now.year + 1, 7),
  color: const Color(0xFF00897B),
  createdAt: DateTime(2026),
);
final debt = Debt(
  id: 'd1',
  direction: DebtDirection.lent,
  person: 'Jean',
  amount: 300,
  currency: eur,
  date: day(20),
  dueDate: day(-10),
  note: 'Réparation de la voiture',
  createdAt: DateTime(2026),
);

Future<void> seed(HiveDataStore store) async {
  await store.setDefaultCurrency(eur);
  final accounts = AccountRepository(store.box(HiveDataStore.accountBoxName));
  await accounts.addEditAccount(mainAccount);
  await accounts.addEditAccount(savings);
  final categories = CategoryRepository(
    store.box(HiveDataStore.categoryBoxName),
  );
  await categories.addOrEditCategory(food);
  await categories.addOrEditCategory(salary);
  final transactions = TransactionRepository(
    store.box(HiveDataStore.transactionBoxName),
  );
  final samples = [
    (salary, 2800.0, 0, 'Salaire de novembre'),
    (food, 64.20, 0, 'Marché'),
    (food, 23.90, 1, null),
    (food, 112.45, 3, 'Supermarché'),
    (food, 18.00, 40, null),
  ];
  for (final (i, (category, amount, daysAgo, comment)) in samples.indexed) {
    await transactions.saveTransaction(
      Transaction(
        id: 't$i',
        categoryId: category.id,
        type: category.categoryType,
        date: day(daysAgo, 9 + i),
        accountId: 'main',
        accountCurrency: eur,
        amountInAccountCurr: amount,
        comment: comment,
      ),
    );
  }
  await TransferRepository(
    store.box(HiveDataStore.transferBoxName),
  ).saveTransfer(transfer);
  await ReminderRepository(
    store.box(HiveDataStore.reminderBoxName),
  ).addOrEditReminder(reminder);
  await BudgetRepository(store.box(HiveDataStore.budgetBoxName)).save(budget);
  await RecurringRepository(
    store.box(HiveDataStore.recurringBoxName),
  ).save(rent);
  final goals = GoalsRepository(
    store.box(HiveDataStore.goalBoxName),
    store.box(HiveDataStore.goalContributionBoxName),
  );
  await goals.saveGoal(goal);
  await goals.addContribution(
    GoalContribution(id: 'c1', goalId: 'g1', amount: 450, date: day(5)),
  );
  final debts = DebtsRepository(
    store.box(HiveDataStore.debtBoxName),
    store.box(HiveDataStore.debtPaymentBoxName),
  );
  await debts.saveDebt(debt);
  await debts.addPayment(
    DebtPayment(id: 'p1', debtId: 'd1', amount: 100, date: day(4)),
  );
}

/// Passes when at most [tolerance] (0..1) of the pixels differ.
class TolerantComparator extends LocalFileComparator {
  TolerantComparator(super.testFile, this.tolerance);

  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) return true;
    final error = await generateFailureOutput(result, golden, basedir);
    throw FlutterError(error);
  }
}

/// The budget card marks how much of the period has elapsed, to the
/// second: the marker moves by a pixel between two runs.
const tolerances = {'budgets': 0.0001};

final screens = <String, Widget Function()>{
  'home': () => const HomeScreen(),
  'overview': () => const OverviewScreen(),
  'all_transactions': () => const AllTransactionsScreen(),
  'transaction_add': () => const TransactionScreen(),
  'transaction_details': () =>
      const TransactionDetailsScreen(transactionId: 't1'),
  'budgets': () => const BudgetsScreen(),
  'budget_add': () => AddBudgetScreen(budget: budget),
  'goal_add': () => AddGoalScreen(goal: goal),
  'goal_details': () => const GoalDetailsScreen(goalId: 'g1'),
  'debts': () => const DebtsScreen(),
  'debt_add': () => AddDebtScreen(debt: debt),
  'debt_details': () => const DebtDetailsScreen(debtId: 'd1'),
  'reminders': () => const ReminderScreen(),
  'reminder_add': () => AddReminderScreen(reminder: reminder),
  'recurring': () => const RecurringScreen(),
  'recurring_edit': () => EditRecurringScreen(series: rent),
  'subscriptions': () => const SubscriptionsScreen(),
  'transfer_history': () => const TransferHistoryScreen(),
  'transfer_new': () => NewTransferScreen(transfer: transfer),
  'accounts': () => const AccountScreen(),
  'account_add': () => AddAccountScreen(account: mainAccount),
  'categories': () => const CategoriesScreen(),
  'category_add': () => AddCategoryScreen(
    args: CategoryArgs(category: food, type: TransactionType.expense),
  ),
  'settings': () => const SettingsScreen(),
  'appearance': () => const AppearanceScreen(),
  'profile': () => const ProfileScreen(),
  'about': () => const AboutScreen(),
  'auth': () => const AuthScreen(),
  'verify_email': () => const VerifyEmailScreen(),
  'onboarding': () => const OnboardingScreen(),
  'lock': () => const LockScreen(),
  'pin_setup': () => const PinSetupScreen(mode: PinSetupMode.enable),
};

void main() {
  late HiveDataStore store;
  late Directory dir;
  final goldens = Platform.environment['GOLDENS_DIR'] ?? 'goldens';

  setUpAll(() async {
    await loadFonts();
    dir = await Directory.systemTemp.createTemp('theme_regression');
    store = HiveDataStore();
    await store.init(path: dir.path);
    await store.openSession('u1');
    await seed(store);
  });

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$name ${mode.name}', (tester) async {
        // GOLDENS_DEVICE=ipad: an iPad Pro 13" (1032 × 1376 points).
        final ipad = Platform.environment['GOLDENS_DEVICE'] == 'ipad';
        tester.view.physicalSize = ipad
            ? const Size(2064, 2752)
            : const Size(1080, 2340);
        tester.view.devicePixelRatio = ipad ? 2 : 2.75;
        addTearDown(tester.view.reset);
        final textScale = double.tryParse(
          Platform.environment['GOLDENS_TEXT_SCALE'] ?? '',
        );
        if (textScale != null) {
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        }
        Intl.defaultLocale = 'fr';
        addTearDown(() => Intl.defaultLocale = null);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              dataStoreProvider.overrideWithValue(store),
              attachmentRepositoryProvider.overrideWithValue(
                AttachmentRepository(Directory('${dir.path}/docs')),
              ),
              sessionProvider.overrideWith(() => SessionController.fixed('u1')),
              authRepositoryProvider.overrideWithValue(FakeAuth()),
              // The version is read from the platform, absent in tests.
              appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
              currentUserProvider.overrideWith(
                (ref) => Stream.value(FakeAuth.user),
              ),
              exchangeRatesProvider.overrideWith(
                (ref, base) async => ExchangeRates(
                  base: 'EUR',
                  rates: {'EUR': 1, 'USD': 1.08},
                  nextUpdateUnix: 4102444800,
                ),
              ),
            ],
            child: TabletFrame(
              background: mode == ThemeMode.dark
                  ? AppTheme.darkTheme.scaffoldBackgroundColor
                  : AppTheme.lightTheme.scaffoldBackgroundColor,
              child: ToastificationWrapper(
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  locale: const Locale('fr'),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: mode,
                  home: screen(),
                ),
              ),
            ),
          ),
        );
        // Lets the streams deliver, the animations finish and the SVGs load.
        for (var i = 0; i < 3; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(seconds: 2));
        }

        final tolerance = tolerances[name];
        if (tolerance != null && !autoUpdateGoldenFiles) {
          final previous = goldenFileComparator;
          goldenFileComparator = TolerantComparator(
            (previous as LocalFileComparator).basedir.resolve('x.dart'),
            tolerance,
          );
          addTearDown(() => goldenFileComparator = previous);
        }
        await expectLater(
          find.byType(TabletFrame),
          matchesGoldenFile(Uri.file('$goldens/${name}_${mode.name}.png')),
        );
      });
    }
  }
}
