// The main journeys of a user, on a real device or simulator: the real app
// (router, screens, Hive on disk), with the sign-in and the cloud faked
// (see support/test_phone.dart).
//
// Run: flutter test integration_test -d <device>
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/fake_remote_store.dart';
import 'support/test_phone.dart';

/// From the welcome pages to the home screen, as a new user: account
/// created, currency chosen, first account with [balance].
Future<void> signUp(WidgetTester tester, {String balance = '500'}) async {
  while (find.text(en.letsStart).evaluate().isEmpty) {
    await tapText(tester, en.next);
  }
  await tapText(tester, en.letsStart);

  await tapText(tester, en.noAccount);
  await fill(tester, en.enterFullName, 'Amani Test');
  await fill(tester, en.enterEmail, 'amani@example.com');
  await fill(tester, en.enterPassword, 'secret-password');
  await tapButton(tester, en.createAccount);

  await setUpFirstAccount(tester, balance: balance);
}

/// The two set-up screens after the first sign-in: euro, then the main
/// account's balance.
Future<void> setUpFirstAccount(
  WidgetTester tester, {
  String balance = '500',
}) async {
  await waitFor(tester, find.text(en.chooseDefaultCurrency));
  await fill(tester, en.searchCurrency, 'EUR');
  await tapText(tester, 'EUR');
  await tapButton(tester, en.next);

  await waitFor(tester, find.text(en.enterMainBalance));
  await tester.enterText(find.byType(TextField).first, balance);
  await settle(tester);
  await tapButton(tester, en.next);
}

/// The date picker, on today.
Future<void> pickToday(WidgetTester tester) async {
  await tapText(tester, en.selectDate);
  await tester.tap(find.text('${DateTime.now().day}').last);
  await settle(tester);
  // calendar_date_picker2's own button, not a Material one.
  await tapText(tester, en.ok);
}

/// "Select account" (the first one still empty), then [name].
Future<void> pickAccount(WidgetTester tester, String name) async {
  await tapText(tester, en.selectAccount);
  await tapText(tester, name);
}

/// An expense of [amount] on the main account, from the home screen.
Future<void> addExpense(WidgetTester tester, String amount) async {
  await tapText(tester, en.expenseLabel);
  await pickToday(tester);
  await pickAccount(tester, en.mainAccount);
  await tester.enterText(find.byType(TextField).first, amount);
  await settle(tester);
  await tapText(tester, en.selectCategory);
  await tapText(tester, en.categoryFood);
  await tapButton(tester, en.saveTransaction);
  await waitFor(tester, find.text(en.saveTransaction), absent: true);
}

/// The bottom bar's tabs are icons.
Future<void> tapTab(WidgetTester tester, IconData icon) async {
  await tester.tap(
    find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.byIcon(icon),
    ),
  );
  await settle(tester);
}

/// The 4 digits of [pin] on the PIN pad.
Future<void> typePin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit).hitTestable().last);
    await settle(tester, const Duration(milliseconds: 200));
  }
  await settle(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign up: welcome pages, new account, first account', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, cloud: FakeServer());
    await signUp(tester, balance: '500');

    // The home screen, with the new account's balance.
    await waitFor(tester, find.textContaining('500'));
    expect(phone.dataStore.didAddFirstAccount(), isTrue);
    await phone.close(tester);
  });

  testWidgets('add an expense: balance and list follow', (tester) async {
    final phone = await TestPhone.start(tester, cloud: FakeServer());
    await signUp(tester, balance: '500');
    await addExpense(tester, '12.50');

    expect(phone.transactions, hasLength(1));
    expect(phone.transactions.single.amountInAccountCurr, 12.5);
    expect(phone.account(en.mainAccount).balance, 487.5);
    await waitFor(tester, find.textContaining('12.50'));
    await phone.close(tester);
  });

  testWidgets('create a monthly budget on all expenses', (tester) async {
    final phone = await TestPhone.start(tester, cloud: FakeServer());
    await signUp(tester);
    await tapText(tester, en.budgetsTitle);
    await tester.tap(find.byTooltip(en.newBudget).first);
    await settle(tester);

    await fill(tester, en.budgetNameHint, 'Monthly spending');
    await tester.enterText(find.byType(TextField).at(1), '300');
    await settle(tester);
    await tapText(tester, en.allExpenses);
    await tapButton(tester, en.createBudget);

    await waitFor(tester, find.text('Monthly spending'));
    expect(phone.budgets.single.name, 'Monthly spending');
    expect(phone.budgets.single.amount, 300);
    await phone.close(tester);
  });

  testWidgets('transfer between two accounts', (tester) async {
    final phone = await TestPhone.start(tester, cloud: FakeServer());
    await signUp(tester, balance: '500');
    await phone.addAccount('Savings', balance: 0);

    await tapText(tester, en.quickTransfer);
    await pickAccount(tester, en.mainAccount);
    await pickAccount(tester, 'Savings');
    await tester.enterText(find.byType(TextField).first, '200');
    await settle(tester);
    // The date is already today here (unlike a transaction).
    await tapButton(tester, en.addTransfer);
    await waitFor(tester, find.text(en.addTransfer), absent: true);

    expect(phone.account(en.mainAccount).balance, 300);
    expect(phone.account('Savings').balance, 200);
    await phone.close(tester);
  });

  testWidgets('PIN lock: set, locks when the app is left, unlocks', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, cloud: FakeServer());
    await signUp(tester);
    await tapTab(tester, Iconsax.profile_circle);
    await tapText(tester, en.settingsTitle);
    await tapText(tester, en.appLock);
    await waitFor(tester, find.text(en.chooseNewPin));
    await typePin(tester, '2580');
    await waitFor(tester, find.text(en.confirmNewPin));
    await typePin(tester, '2580');
    await waitFor(tester, find.text(en.chooseNewPin), absent: true);
    // Locks as soon as the app is left (1 minute by default).
    await tapText(tester, en.lockAfter);
    await tapText(tester, en.lockImmediately);

    // Away from the app, then back: the lock screen.
    await leaveAndComeBack(tester);
    await waitFor(tester, find.text(en.enterPin));
    await typePin(tester, '1111');
    await waitFor(tester, find.text(en.wrongPin));
    await typePin(tester, '2580');
    await waitFor(tester, find.text(en.enterPin), absent: true);
    await phone.close(tester);
  });

  testWidgets('sign out, then sign in on a new phone: data synced', (
    tester,
  ) async {
    final cloud = FakeServer();
    final first = await TestPhone.start(tester, cloud: cloud);
    await signUp(tester, balance: '500');
    await addExpense(tester, '12.50');
    await settle(tester, const Duration(seconds: 2));

    await tapTab(tester, Iconsax.profile_circle);
    await tapText(tester, en.logout);
    // The dialog's button (its title and the Profile row behind have the
    // same words).
    await waitFor(tester, find.text(en.logoutConfirm));
    await tapButton(tester, en.logout);
    await waitFor(tester, find.text(en.signIn));
    await first.close(tester);

    // A new phone: nothing on it, the account's data in the cloud.
    final second = await TestPhone.start(tester, cloud: cloud);
    while (find.text(en.letsStart).evaluate().isEmpty) {
      await tapText(tester, en.next);
    }
    await tapText(tester, en.letsStart);
    await fill(tester, en.enterEmail, 'amani@example.com');
    await fill(tester, en.enterPassword, 'secret-password');
    await tapButton(tester, en.signIn);

    // Straight to the home screen: no set-up again.
    await waitFor(tester, find.textContaining('12.50'));
    expect(find.text(en.chooseDefaultCurrency), findsNothing);
    expect(second.transactions, hasLength(1));
    expect(second.account(en.mainAccount).balance, 487.5);
    await second.close(tester);
  });
}
