// A tour of the whole app, as a user would take it: the real router and
// screens, on the sample data of the screen captures, with a signed-in
// fake account. Any exception, overflow or dead button fails the tour.
//
// Run: flutter test test_regression/app_tour_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/app.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

import 'screens_golden_test.dart' show FakeAuth, seed, loadFonts;

/// Notifications are the phone's: nothing to schedule in the tour.
class FakeNotifications implements NotificationService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.isMethod ? Future<void>.value() : null;
}

late HiveDataStore store;
late Directory dir;
final now = DateTime.now();

/// Each trip is a new user with the sample data, so it starts afresh.
/// (Closing or wiping Hive boxes between trips would wait forever on the
/// last trip's writes, made on the test's fake clock.)
var trip = 0;
var user = FakeAuth.user;

/// The signed-in account of the trip.
class TripAuth extends FakeAuth {
  @override
  AppUser? get currentUser => user;

  @override
  Stream<AppUser?> authStateChanges() => Stream.value(user);

  @override
  Stream<AppUser?> userChanges() => Stream.value(user);
}

/// Real disk work runs outside the fake clock, where it would never finish.
Future<void> freshData(WidgetTester tester) => tester.runAsync(() async {
  user = AppUser(
    uid: 'u${++trip}',
    email: FakeAuth.user.email,
    displayName: FakeAuth.user.displayName,
  );
  await store.openSession(user.uid);
  await seed(store);
});

Future<void> startApp(WidgetTester tester) async {
  await freshData(tester);
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dataStoreProvider.overrideWithValue(store),
        notificationServiceProvider.overrideWithValue(FakeNotifications()),
        attachmentRepositoryProvider.overrideWithValue(
          AttachmentRepository(Directory('${dir.path}/docs')),
        ),
        sessionProvider.overrideWith(() => SessionController.fixed(user.uid)),
        authRepositoryProvider.overrideWithValue(TripAuth()),
        currentUserProvider.overrideWith((ref) => Stream.value(user)),
        exchangeRatesProvider.overrideWith(
          (ref, base) async => ExchangeRates(
            base: 'EUR',
            rates: {'EUR': 1, 'USD': 1.08},
            nextUpdateUnix: 4102444800,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
  await settle(tester, const Duration(seconds: 5));
}

/// Lets streams, animations and the welcome splash finish.
Future<void> settle(
  WidgetTester tester, [
  Duration time = const Duration(seconds: 1),
]) async {
  final steps = time.inMilliseconds ~/ 100;
  for (var i = 0; i < steps; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _shots = Platform.environment['TOUR_SHOTS'];

/// Writes a capture of the screen when TOUR_SHOTS is set (a folder).
Future<void> shot(String name) async {
  if (_shots == null) return;
  final previous = autoUpdateGoldenFiles;
  autoUpdateGoldenFiles = true;
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile(Uri.file('$_shots/$name.png')),
  );
  autoUpdateGoldenFiles = previous;
}

/// Taps the widget showing [text] and lets the app react.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).hitTestable().first);
  await settle(tester);
}

/// The bottom bar shows its tabs as icons.
const _tabs = {
  'Overview': Iconsax.chart_2,
  'Wallet': Iconsax.wallet_1,
  'Profile': Iconsax.profile_circle,
};

Future<void> tapTab(WidgetTester tester, String tab) async {
  await tester.tap(
    find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.byIcon(_tabs[tab]!),
    ),
  );
  await settle(tester);
}

/// The system back (Android button, iOS swipe).
Future<void> goBack(WidgetTester tester) async {
  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
  await tester.binding.handlePopRoute();
  await settle(tester, const Duration(seconds: 2));
}

/// Lets the success toasts close: none may outlive the test.
Future<void> finish(WidgetTester tester) =>
    settle(tester, const Duration(seconds: 6));

void main() {
  setUpAll(() async {
    await loadFonts();
    dir = await Directory.systemTemp.createTemp('app_tour');
    store = HiveDataStore();
    await store.init(path: dir.path);
  });

  testWidgets('add an expense: date, account, category by search', (
    tester,
  ) async {
    await startApp(tester);
    await tapText(tester, 'Expense');
    // Nothing chosen for the user: they pick the date and the account.
    expect(find.text('Select date'), findsOneWidget);
    expect(find.text('Select account'), findsOneWidget);
    await tapText(tester, 'Select date');
    await tester.tap(find.text('${now.day}').last);
    await settle(tester);
    await tapText(tester, 'OK');
    await tapText(tester, 'Select account');
    await tapText(tester, 'Compte courant');

    await tester.enterText(find.byType(TextField).first, '12.50');
    await settle(tester);
    await tapText(tester, 'Select category');
    await tester.enterText(find.byType(TextField).last, 'cour');
    await settle(tester);
    await tapText(tester, 'Courses');
    await tapText(tester, 'Save transaction');
    await settle(tester, const Duration(seconds: 2));
    await shot('expense_saved');

    expect(find.text('Add transaction'), findsNothing);
    expect(find.text('- € 12.50'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('edit then delete a transaction', (tester) async {
    await startApp(tester);
    await tapText(
      tester,
      'Marché · 17/12/2026'.replaceFirst(
        '17/12/2026',
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
      ),
    );
    await tester.tap(find.byTooltip('Edit'));
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('64.20'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '70');
    await settle(tester);
    await tapText(tester, 'Save changes');
    // Still the edited transaction while saving (the router used to
    // rebuild the page without it: "saved" instead of "updated").
    expect(find.text('Transaction updated'), findsOneWidget);
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('- € 70.00'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete transaction'));
    await settle(tester);
    await tapText(tester, 'Delete');
    await settle(tester, const Duration(seconds: 2));
    // Back home, the amount returned to the balance.
    expect(find.text('€ 10,107.54'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a transfer moves money between accounts, converted', (
    tester,
  ) async {
    await startApp(tester);
    await tapText(tester, 'Transfer');
    await tapText(tester, 'Select account');
    await tapText(tester, 'Compte courant');
    await tapText(tester, 'Select account');
    await tapText(tester, 'Épargne');
    await tester.enterText(find.byType(TextField).first, '100');
    await settle(tester);
    // Converted at the day's rate (1 EUR = 1.08 USD in this tour).
    expect(find.text('108.00'), findsOneWidget);
    await tapText(tester, 'Add transfer');
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('New transfer'), findsNothing);

    await tapTab(tester, 'Profile');
    await tapText(tester, 'Accounts');
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('€ 2,350.75'), findsWidgets);
    expect(find.text(r'$ 8,308.00'), findsWidgets);
    await finish(tester);
  });

  testWidgets('every tab and Profile entry opens, and back returns', (
    tester,
  ) async {
    await startApp(tester);
    for (final tab in ['Overview', 'Wallet', 'Profile']) {
      await tapTab(tester, tab);
      await shot('tab_$tab');
    }
    for (final entry in [
      'Accounts',
      'Subscriptions & bills',
      'Debts & loans',
      'Recurring transactions',
      'Categories',
      'Reminders',
      'Settings',
    ]) {
      await tester.scrollUntilVisible(
        find.text(entry),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tapText(tester, entry);
      await settle(tester, const Duration(seconds: 2));
      await shot('profile_$entry');
      await goBack(tester);
      expect(find.text('My money'), findsOneWidget, reason: 'back from $entry');
    }
  });

  testWidgets('money to a goal, a debt repayment, a new budget', (
    tester,
  ) async {
    await startApp(tester);
    await tapTab(tester, 'Wallet');
    await tapText(tester, 'Goals');
    await tapText(tester, 'Vacances');
    await tapText(tester, 'Add money');
    await tester.enterText(find.byType(TextField).first, '50');
    await settle(tester);
    await tapText(tester, 'Save');
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('€ 500.00'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    await goBack(tester);

    await tapText(tester, 'Budgets');
    await tester.tap(find.byIcon(Iconsax.add_square));
    await settle(tester, const Duration(seconds: 2));
    await tester.enterText(find.byType(TextField).first, 'Loisirs');
    await tester.enterText(find.byType(TextField).at(1), '150');
    await settle(tester);
    await tapText(tester, 'Create budget');
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('Loisirs'), findsOneWidget);

    await tapTab(tester, 'Profile');
    await tapText(tester, 'Debts & loans');
    await tapText(tester, 'Jean');
    await tapText(tester, 'Record a repayment');
    await tester.enterText(find.byType(TextField).first, '50');
    await settle(tester);
    await tapText(tester, 'Save');
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('€ 150.00 left of € 300.00'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a reminder: OK keeps the date shown, no comment needed', (
    tester,
  ) async {
    await startApp(tester);
    await tapTab(tester, 'Profile');
    await tapText(tester, 'Reminders');
    await tapText(tester, 'New reminder');
    await tester.enterText(find.byType(TextField).first, 'Payer le loyer');
    await settle(tester);
    await tapText(tester, 'Select a date');
    await tapText(tester, 'OK');
    await tapText(tester, 'Select a time');
    await tapText(tester, 'OK');
    await tapText(tester, 'Save');
    await settle(tester, const Duration(seconds: 2));
    await shot('reminder_saved');

    expect(find.text('New reminder'), findsOneWidget); // The list's button.
    final names = find
        .textContaining('Payer')
        .evaluate()
        .map((e) => (e.widget as Text).data)
        .toList();
    // Soonest first: today's before the one in three days.
    expect(names, ['Payer le loyer', "Payer la facture d'eau"]);
    await finish(tester);
  });

  testWidgets('Profile > Categories: open a category, then create one', (
    tester,
  ) async {
    await startApp(tester);
    await tapTab(tester, 'Profile');
    await tapText(tester, 'Categories');
    await tapText(tester, 'Courses');
    await settle(tester, const Duration(seconds: 2));
    // The category's own screen, not a crash on a missing route.
    expect(find.byTooltip('Delete category'), findsOneWidget);
    await goBack(tester);

    await tapText(tester, 'Create');
    await settle(tester, const Duration(seconds: 2));
    await tester.enterText(find.byType(TextField).first, 'Cadeaux');
    await settle(tester);
    await tapText(tester, 'Create category');
    await settle(tester, const Duration(seconds: 2));
    expect(find.text('Cadeaux'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('search ignores accents', (tester) async {
    await startApp(tester);
    await tapText(tester, 'See all');
    await tester.enterText(find.byType(TextField).first, 'marche');
    await settle(tester);
    expect(find.textContaining('Marché'), findsOneWidget);
    expect(find.textContaining('Supermarché'), findsOneWidget);
    expect(find.text('Salaire'), findsNothing);
  });
}
