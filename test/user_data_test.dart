// Reading StateNotifier.state from outside the class is fine in tests.
// ignore_for_file: invalid_use_of_protected_member

import 'dart:async';
import 'dart:io';

import 'package:matumizi/src/features/sync/data/money_codecs.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'helpers/fake_analytics.dart';
import 'helpers/fake_remote_store.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

Account account(String id, double balance) => Account(
  id: id,
  name: id,
  currency: eur,
  balance: balance,
  iconName: 'wallet.svg',
  iconColor: Colors.blue,
);

Transaction expense(String id, String accountId, double amount) => Transaction(
  id: id,
  categoryId: 'food',
  type: TransactionType.expense,
  date: DateTime(2026, 10, 20),
  accountId: accountId,
  accountCurrency: eur,
  amountInAccountCurr: amount,
);

const food = Category(
  id: 'food',
  title: 'Food',
  iconName: 'food.svg',
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);

Future<void> settle() async {
  for (var i = 0; i < 30; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Waits, in real time, until [done] is true (at most 2 s). Use it when the
/// work behind it writes to disk: a slow machine (CI) needs more than a few
/// event-loop turns.
Future<void> eventually(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late Directory dir;
  late HiveDataStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('user_data_test');
    store = HiveDataStore();
    await store.init(path: dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Box<Account> accounts() => store.box<Account>(HiveDataStore.accountBoxName);
  Box<Transaction> transactions() =>
      store.box<Transaction>(HiveDataStore.transactionBoxName);

  group('separation by user', () {
    test("a user never sees another user's data", () async {
      await store.openSession('alice');
      await accounts().add(account('alice-main', 100));
      await store.setDidAddFirstAccount(true);
      await store.setDefaultCurrency(eur);
      store.closeSession();

      await store.openSession('bob');
      expect(accounts().isEmpty, isTrue);
      expect(store.didAddFirstAccount(), isFalse);
      expect(store.getDefaultCurrency().code, 'USD');
      store.closeSession();

      await store.openSession('alice');
      expect(accounts().values.single.id, 'alice-main');
      expect(store.didAddFirstAccount(), isTrue);
      expect(store.getDefaultCurrency().code, 'EUR');
    });

    test('signed out: no user box can be reached', () async {
      expect(() => accounts(), throwsStateError);
      expect(store.didAddFirstAccount(), isFalse);
      expect(store.getDefaultCurrency().code, 'USD');
    });

    test('onboarding is remembered for the device', () async {
      expect(store.wasOnboarded, isFalse);
      await store.openSession('alice');
      expect(store.wasOnboarded, isTrue);
    });
  });

  group('data from before accounts were separated', () {
    Future<void> writeLegacyData() async {
      final legacyAccounts = await Hive.openBox<Account>(
        HiveDataStore.accountBoxName,
      );
      await legacyAccounts.add(account('main', 900));
      final legacyTransactions = await Hive.openBox<Transaction>(
        HiveDataStore.transactionBoxName,
      );
      await legacyTransactions.add(expense('t1', 'main', 100));
      final legacyFlags = await Hive.openBox<bool>(HiveDataStore.flagBoxName);
      await legacyFlags.put(HiveDataStore.didAddFirstAccountKey, true);
      final legacyCategories = await Hive.openBox<Category>(
        HiveDataStore.categoryBoxName,
      );
      await legacyCategories.add(food);
    }

    test('goes to the first user who signs in, and only to them', () async {
      await writeLegacyData();

      await store.openSession('alice');
      expect(accounts().values.single.id, 'main');
      expect(transactions().values.single.id, 't1');
      expect(store.didAddFirstAccount(), isTrue);
      expect(
        store.box<Category>(HiveDataStore.categoryBoxName).values.single.id,
        'food',
      );
      // The shared boxes are gone once copied.
      expect(await Hive.boxExists(HiveDataStore.accountBoxName), isFalse);
      store.closeSession();

      await store.openSession('bob');
      expect(accounts().isEmpty, isTrue);
    });

    test('opening balances are derived from the current balance', () async {
      await writeLegacyData();
      await store.openSession('alice');

      // 900 now, after a 100 expense: it was opened with 1000.
      final main = accounts().values.single;
      expect(main.balance, 900);
      expect(main.openingBalance, 1000);
    });
  });

  test('editing a balance by hand moves the opening balance', () async {
    await store.openSession('alice');
    final repo = AccountRepository(accounts());
    await repo.addEditAccount(account('main', 1000));
    await transactions().add(expense('t1', 'main', 100));
    await repo.updateAccountBalance('main', 100, TransactionType.expense);
    expect(accounts().values.single.balance, 900);

    // The user corrects the balance to 950 (forgot a 50 refund).
    await repo.addEditAccount(account('main', 950));
    expect(accounts().values.single.openingBalance, 1050);

    // Rebuilding from the facts gives the same balance.
    await repo.recomputeBalances(transactions().values, const <Transfer>[]);
    expect(accounts().values.single.balance, 950);
  });

  group('UserSync', () {
    // Signing in on a new phone: the accounts come from the cloud, but the
    // "setup done" flag was never uploaded by the first phone (older
    // version). The setup screens must not show again.
    test('a new phone with synced accounts skips the setup', () async {
      final server = FakeServer();
      server.collection('accounts')['main'] = accountCodec.encode(
        account('main', 250),
      );
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => FakeDevice(server),
        defaultCategories: () => [food],
      );
      await store.openSession('alice');
      expect(store.didAddFirstAccount(), isFalse);

      await sync.open('alice', existingUser: true);
      await settle();

      expect(store.didAddFirstAccount(), isTrue);
      // The flag is set and sent to the cloud for the next phones.
      expect(
        store
            .box<bool>(HiveDataStore.flagBoxName)
            .get(HiveDataStore.didAddFirstAccountKey),
        isTrue,
      );
      expect(server.live('settings')['profile']?['didAddFirstAccount'], isTrue);
      await sync.close();
      await settle();
    });

    test('the first sync of a session is timed', () async {
      final performance = FakePerformanceClient();
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => FakeDevice(FakeServer()),
        defaultCategories: () => [food],
        performance: performance,
      );
      await store.openSession('alice');
      await sync.open('alice', existingUser: true);
      await settle();

      final trace = performance.traces.single;
      expect(trace.name, 'initial_sync');
      expect(trace.stopped, isTrue);
      expect(trace.attributes, {'local_data': 'no', 'existing_user': 'yes'});
      await sync.close();
      await settle();
    });

    test('an account alone means setup is done', () async {
      await store.openSession('alice');
      expect(store.didAddFirstAccount(), isFalse);
      await accounts().add(account('main', 10));
      expect(store.didAddFirstAccount(), isTrue);
    });

    test('a new user gets the default categories once', () async {
      final server = FakeServer();
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => FakeDevice(server),
        defaultCategories: () => [food],
      );
      await store.openSession('alice');
      await sync.open('alice');
      await settle();

      expect(store.box<Category>(HiveDataStore.categoryBoxName).length, 1);
      // ...and they are backed up.
      expect(server.live('categories').keys, ['food']);
      await sync.close();
      await settle();
    });

    test('a second phone does not duplicate the categories', () async {
      final server = FakeServer();
      // The user's categories, saved from their first phone.
      server.collection('categories')['mine'] = {
        'id': 'mine',
        'title': 'My food',
        'iconName': 'food.svg',
        'iconColor': 0xFF4CAF50,
        'categoryType': 'expense',
      };
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => FakeDevice(server),
        defaultCategories: () => [food],
      );
      await store.openSession('alice');
      await sync.open('alice');
      await settle();

      final titles = store
          .box<Category>(HiveDataStore.categoryBoxName)
          .values
          .map((c) => c.title);
      expect(titles, ['My food']);
      await sync.close();
      await settle();
    });

    test('offline: default categories wait for the server', () async {
      final server = FakeServer();
      final device = FakeDevice(server)..goOffline();
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => device,
        defaultCategories: () => [food],
      );
      await store.openSession('alice');
      // Doesn't wait the full timeout in the test: offline means no server
      // snapshot, so open() falls back after initialSyncTimeout.
      final opening = sync.open('alice');
      await settle();
      device.goOnline();
      await opening.timeout(UserSync.initialSyncTimeout * 2);
      await settle();

      expect(store.box<Category>(HiveDataStore.categoryBoxName).length, 1);
      await sync.close();
      await settle();
    });
    test('restart offline: the data on the phone shows at once', () async {
      final server = FakeServer();
      final device = FakeDevice(server)..goOffline();
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => device,
        defaultCategories: () => [food],
      );
      await store.openSession('alice');
      // Synced in an earlier session.
      await store.box<Category>(HiveDataStore.categoryBoxName).add(food);

      final watch = Stopwatch()..start();
      await sync.open('alice', existingUser: true);

      expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
      expect(store.box<Category>(HiveDataStore.categoryBoxName).length, 1);
      await sync.close();
      await settle();
    });

    test('restart: the cloud catches up in the background', () async {
      final server = FakeServer();
      server.collection('accounts')['cash'] = {
        'id': 'cash',
        'name': 'Cash',
        'currency': {'code': 'USD', 'name': 'US Dollar', 'symbol': r'$'},
        'openingBalance': 10,
        'iconName': 'wallet',
        'iconColor': 0xFF4CAF50,
        'isDefault': true,
      };
      final device = FakeDevice(server)..goOffline();
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => device,
        defaultCategories: () => [food],
      );
      await store.openSession('alice');
      await store.box<Category>(HiveDataStore.categoryBoxName).add(food);
      await sync.open('alice', existingUser: true);
      expect(accounts().isEmpty, isTrue);

      device.goOnline();
      bool caughtUp() =>
          accounts().isNotEmpty &&
          store
                  .box<bool>(HiveDataStore.flagBoxName)
                  .get(HiveDataStore.didAddFirstAccountKey) ==
              true;
      await eventually(caughtUp);

      expect(accounts().values.single.name, 'Cash');
      expect(
        store
            .box<bool>(HiveDataStore.flagBoxName)
            .get(HiveDataStore.didAddFirstAccountKey),
        isTrue,
      );
      await sync.close();
      await settle();
    });
  });

  test('SessionController opens the user before switching to them', () async {
    final auth = StreamController<AppUser?>();
    final opened = <String>[];
    final container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(
          () => SessionController(
            dataStore: store,
            authChanges: auth.stream,
            onOpen: (uid) async => opened.add(uid),
          ),
        ),
      ],
    );
    String? uid() => container.read(sessionProvider);

    // Opening boxes is real disk I/O: wait for the switch, not microtasks.
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 200 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    auth.add(const AppUser(uid: 'alice', email: 'a@x.io'));
    await until(() => uid() == 'alice');
    expect(uid(), 'alice');
    expect(store.uid, 'alice');
    expect(opened, ['alice']);

    auth.add(null);
    await until(() => uid() == null);
    expect(uid(), isNull);
    expect(store.uid, isNull);

    container.dispose();
    await auth.close();
  });
}
