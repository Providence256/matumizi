import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/authentication/data/fake_auth_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/data/fake_exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/demo/data/demo_seed.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

void main() {
  late Directory dir;
  late HiveDataStore store;
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));
  // A day early in the month: the rent of the 5th is still to come.
  final now = DateTime(2026, 12, 3, 15);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('demo_mode');
    store = HiveDataStore();
    await store.init(path: dir.path);
    await store.openSession('demo');
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  List<T> all<T>(String box) => store.box<T>(box).values.toList();

  group('DemoSeed', () {
    test('fills every screen: accounts, transactions, plans', () async {
      await DemoSeed(store, fr, now: now).reset();

      expect(all<Account>(HiveDataStore.accountBoxName), hasLength(4));
      expect(
        all<Transaction>(HiveDataStore.transactionBoxName).length,
        greaterThan(15),
      );
      expect(all<Category>(HiveDataStore.categoryBoxName), isNotEmpty);
      expect(all<Transfer>(HiveDataStore.transferBoxName), hasLength(1));
      expect(all<Budget>(HiveDataStore.budgetBoxName), hasLength(1));
      expect(all<SavingsGoal>(HiveDataStore.goalBoxName), hasLength(1));
      expect(all<Debt>(HiveDataStore.debtBoxName), hasLength(2));
      expect(all<Reminder>(HiveDataStore.reminderBoxName), hasLength(2));
      expect(
        all<RecurringTransaction>(HiveDataStore.recurringBoxName),
        hasLength(2),
      );
      expect(store.getDefaultCurrency().code, 'USD');
      expect(store.didAddFirstAccount(), isTrue);
    });

    test('no transaction is dated after now', () async {
      await DemoSeed(store, fr, now: now).reset();

      final dates = all<Transaction>(
        HiveDataStore.transactionBoxName,
      ).map((t) => t.date);
      expect(dates.every((d) => !d.isAfter(now)), isTrue);
      // The rent of the 5th: last month's only, this one is still to come.
      final rents = all<Transaction>(
        HiveDataStore.transactionBoxName,
      ).where((t) => t.id.startsWith('demo-rent'));
      expect(rents, hasLength(1));
    });

    test('every reference points to existing data', () async {
      await DemoSeed(store, en, now: now).reset();

      final categories = {
        for (final c in all<Category>(HiveDataStore.categoryBoxName)) c.id,
      };
      final accounts = {
        for (final a in all<Account>(HiveDataStore.accountBoxName)) a.id,
      };
      for (final t in all<Transaction>(HiveDataStore.transactionBoxName)) {
        expect(categories, contains(t.categoryId), reason: t.id);
        expect(accounts, contains(t.accountId), reason: t.id);
      }
      final budget = all<Budget>(HiveDataStore.budgetBoxName).single;
      expect(categories, containsAll(budget.categoryIds));
    });

    test('balances follow the transactions and the transfer', () async {
      await DemoSeed(store, fr, now: now).reset();

      final accounts = AccountRepository(
        store.box(HiveDataStore.accountBoxName),
      );
      final balances = {for (final a in accounts.getAll()) a.id: a};
      // Opening balance moved by the transactions.
      for (final account in balances.values.where((a) => a.id != 'savings')) {
        expect(
          account.balance,
          isNot(account.openingBalance),
          reason: account.id,
        );
        expect(account.balance, greaterThan(0), reason: account.id);
      }
      // The savings account has no transaction: unchanged.
      expect(balances['savings']!.balance, 2400);
    });

    test('in the app language, and again in another one', () async {
      await DemoSeed(store, fr, now: now).reset();
      final frNames = all<Account>(
        HiveDataStore.accountBoxName,
      ).map((a) => a.name);
      expect(frNames, containsAll(['Banque', 'Espèces', 'Épargne']));

      await DemoSeed(store, en, now: now).reset();

      final accounts = all<Account>(HiveDataStore.accountBoxName);
      expect(
        accounts.map((a) => a.name),
        containsAll(['Bank', 'Cash', 'Savings']),
      );
      // Rebuilt, not added to the French data.
      expect(accounts, hasLength(4));
      expect(
        all<Category>(HiveDataStore.categoryBoxName).map((c) => c.title),
        contains(en.categoryGroceries),
      );
    });
  });

  group('FakeAuthRepository', () {
    test('starts signed in, verified, and can sign out and in', () async {
      final auth = FakeAuthRepository();
      expect(auth.currentUser?.uid, 'demo');
      expect(auth.currentUser?.emailVerified, isTrue);
      expect(await auth.authStateChanges().first, isNotNull);

      await auth.signOut();
      expect(auth.currentUser, isNull);
      await auth.signIn('x@y.z', 'secret');
      expect(auth.currentUser?.uid, 'demo');
    });
  });

  group('FakeExchangeRateRemoteRepository', () {
    test('fixed rates from any base, valid for a day', () async {
      final repository = FakeExchangeRateRemoteRepository(now: () => now);

      final usd = await repository.fetchExchangeRates('USD');
      expect(usd.rates['CDF'], 2850);
      final cdf = await repository.fetchExchangeRates('CDF');
      expect(cdf.rates['USD'], closeTo(1 / 2850, 1e-9));
      expect(
        usd.nextUpdateUnix,
        now.add(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000,
      );
    });
  });
}
