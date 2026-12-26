import 'package:matumizi/src/features/account/data/account_adapter.dart';
import 'package:matumizi/src/features/budget/data/budget_adapter.dart';
import 'package:matumizi/src/features/category/data/category_adapter.dart';
import 'package:matumizi/src/features/currency/data/currency_adapter.dart';
import 'package:matumizi/src/features/reminder/data/reminder_adapter.dart';
import 'package:matumizi/src/features/transaction/data/transaction_adapter.dart';
import 'package:matumizi/src/features/transfer/data/transfer_adapter.dart';
import 'dart:typed_data';

import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/features/sync/data/money_codecs.dart';
import 'package:matumizi/src/features/sync/data/planning_codecs.dart';
import 'package:matumizi/src/features/sync/application/sync_service.dart';
import 'package:matumizi/src/features/sync/application/settings_sync.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/data/reminder_frequency_option_adapter.dart';
import 'package:matumizi/src/features/reminder/data/time_of_day_adapter.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/transaction/data/transaction_type_adapter.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/utils/local_storage/adapters/color_adapter.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'helpers/fake_remote_store.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

/// One phone: its own boxes and its own connection to the shared server.
class Phone {
  Phone._(this.name, this.cloud);

  final String name;
  final FakeDevice cloud;
  late final Box<Account> accounts;
  late final Box<Category> categories;
  late final Box<Transaction> transactions;
  late final Box<Transfer> transfers;
  late final Box<Budget> budgets;
  late final Box<Reminder> reminders;
  late final Box<bool> flags;
  late final Box<dynamic> currency;
  SyncService? sync;

  static Future<Phone> create(String name, FakeServer server) async {
    final phone = Phone._(name, FakeDevice(server));
    Future<Box<T>> open<T>(String box) =>
        Hive.openBox<T>('$name-$box', bytes: Uint8List(0));
    phone
      ..accounts = await open('accounts')
      ..categories = await open('categories')
      ..transactions = await open('transactions')
      ..transfers = await open('transfers')
      ..budgets = await open('budgets')
      ..reminders = await open('reminders')
      ..flags = await open('flags')
      ..currency = await open('currency');
    return phone;
  }

  void startSync() {
    sync = SyncService(
      remote: cloud,
      collections: [
        SyncCollection('accounts', accounts, accountCodec),
        SyncCollection('categories', categories, categoryCodec),
        SyncCollection('transactions', transactions, transactionCodec),
        SyncCollection('transfers', transfers, transferCodec),
        SyncCollection('budgets', budgets, budgetCodec),
        SyncCollection('reminders', reminders, reminderCodec),
      ],
      settings: SettingsSync(
        remote: cloud,
        currencyBox: currency,
        flags: flags,
        currencyKey: 'currency',
        didAddFirstAccountKey: 'didAddFirstAccount',
      ),
    )..start();
  }

  AccountRepository get accountRepo => AccountRepository(accounts);

  Future<void> recomputeBalances() =>
      accountRepo.recomputeBalances(transactions.values, transfers.values);

  /// Records an expense the way the app does: the transaction, then the
  /// balance, both stored locally.
  Future<void> spend(String id, double amount) async {
    await transactions.add(expense(id, amount));
    await accountRepo.updateAccountBalance(
      'main',
      amount,
      TransactionType.expense,
    );
  }

  double get balance => accounts.values.single.balance;

  Future<void> dispose() async {
    await sync?.dispose();
    for (final box in [
      accounts,
      categories,
      transactions,
      transfers,
      budgets,
      reminders,
      flags,
      currency,
    ]) {
      await box.close();
    }
  }
}

Account mainAccount({double opening = 1000}) => Account(
  id: 'main',
  name: 'Main',
  currency: eur,
  balance: opening,
  iconName: 'wallet.svg',
  iconColor: Colors.blue,
);

Transaction expense(String id, double amount, {List<String>? images}) =>
    Transaction(
      id: id,
      categoryId: 'food',
      type: TransactionType.expense,
      date: DateTime(2026, 10, 20, 12),
      accountId: 'main',
      accountCurrency: eur,
      amountInAccountCurr: amount,
      images: images ?? const [],
      comment: 'lunch',
    );

/// Lets the streams and the async box writes run.
Future<void> settle() async {
  for (var i = 0; i < 30; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FakeServer server;
  final phones = <Phone>[];

  setUpAll(() {
    void register<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter<T>(adapter);
      }
    }

    register(AccountAdapter());
    register(CategoryAdapter());
    register(TransactionAdapter());
    register(TransferAdapter());
    register(BudgetAdapter());
    register(ReminderAdapter());
    register(CurrencyAdapter());
    register(ColorAdapter());
    register(TransactionTypeAdapter());
    register(ReminderFrequencyOptionAdapter());
    register(TimeOfDayAdapter());
  });

  setUp(() => server = FakeServer());

  tearDown(() async {
    for (final phone in phones) {
      await phone.dispose();
    }
    phones.clear();
  });

  Future<Phone> phone(String name) async {
    final p = await Phone.create(name, server);
    phones.add(p);
    return p;
  }

  test('existing data is backed up on first contact with the server', () async {
    final a = await phone('a');
    await a.accounts.add(mainAccount());
    await a.spend('t1', 100);

    a.startSync();
    await settle();

    expect(server.live('accounts').keys, ['main']);
    expect(server.live('transactions').keys, ['t1']);
    // The balance itself is never uploaded: only the opening balance.
    expect(server.live('accounts')['main']!['openingBalance'], 1000);
    expect(server.live('accounts')['main']!.containsKey('balance'), isFalse);
  });

  test('a new phone downloads everything and rebuilds balances', () async {
    final a = await phone('a');
    await a.accounts.add(mainAccount());
    await a.spend('t1', 100);
    a.startSync();
    await settle();

    final b = await phone('b');
    b.startSync();
    await b.sync!.initialSync;
    await settle();
    await b.recomputeBalances();

    expect(b.transactions.values.single.id, 't1');
    expect(b.balance, 900);
    expect(a.balance, 900);
  });

  test('edits and deletions reach the other phone, without echoes', () async {
    final a = await phone('a');
    final b = await phone('b');
    await a.accounts.add(mainAccount());
    await a.transactions.add(expense('t1', 10));
    a.startSync();
    b.startSync();
    await settle();
    expect(b.transactions.values.single.amountInAccountCurr, 10);

    await a.transactions.putAt(0, expense('t1', 25));
    await settle();
    expect(b.transactions.values.single.amountInAccountCurr, 25);

    await a.transactions.deleteAt(0);
    await settle();
    expect(b.transactions.isEmpty, isTrue);
    // Kept as a tombstone on the server.
    expect(server.collection('transactions').containsKey('t1'), isTrue);
    expect(server.live('transactions'), isEmpty);

    // B only received: it never wrote anything back.
    expect(b.cloud.writes, isEmpty);
  });

  test('expenses made offline on two phones add up', () async {
    final a = await phone('a');
    final b = await phone('b');
    await a.accounts.add(mainAccount());
    a.startSync();
    b.startSync();
    await settle();
    await b.recomputeBalances();
    expect(b.balance, 1000);

    a.cloud.goOffline();
    b.cloud.goOffline();
    await a.spend('ta', 100); // A: 900
    await b.spend('tb', 50); // B: 950
    await settle();

    a.cloud.goOnline();
    b.cloud.goOnline();
    await settle();
    await a.recomputeBalances();
    await b.recomputeBalances();

    expect(a.transactions.values.map((t) => t.id).toSet(), {'ta', 'tb'});
    expect(b.transactions.values.map((t) => t.id).toSet(), {'ta', 'tb'});
    expect(a.balance, 850);
    expect(b.balance, 850);
  });

  test('a deletion made offline is not undone by the other phone', () async {
    final a = await phone('a');
    final b = await phone('b');
    await a.transactions.add(expense('t1', 10));
    a.startSync();
    b.startSync();
    await settle();

    b.cloud.goOffline();
    await b.transactions.deleteAt(0);
    await settle();
    // A, still online, edits something else meanwhile.
    await a.transactions.add(expense('t2', 5));
    await settle();

    b.cloud.goOnline();
    await settle();

    expect(a.transactions.values.map((t) => t.id), ['t2']);
    expect(b.transactions.values.map((t) => t.id), ['t2']);
  });

  test('photo paths go with the transaction; old absolute ones stay', () async {
    final a = await phone('a');
    final b = await phone('b');
    await a.transactions.add(
      expense('t1', 10, images: ['attachments/receipt.jpg', '/old/photo.jpg']),
    );
    a.startSync();
    b.startSync();
    await settle();

    expect(server.live('transactions')['t1']!['images'], [
      'attachments/receipt.jpg',
    ]);
    expect(b.transactions.values.single.images, ['attachments/receipt.jpg']);

    // B edits the amount: A keeps its photo from an older version too.
    await b.transactions.putAt(
      0,
      expense('t1', 12, images: ['attachments/receipt.jpg']),
    );
    await settle();
    expect(a.transactions.values.single.amountInAccountCurr, 12);
    expect(a.transactions.values.single.images, [
      'attachments/receipt.jpg',
      '/old/photo.jpg',
    ]);
  });

  test('photo paths from the cloud that are not ours are dropped', () async {
    final b = await phone('b');
    server.collection('transactions')['t1'] = {
      ...transactionCodec.encode(expense('t1', 10)),
      'images': ['../../secret.db', 'attachments/ok.jpg', 42],
    };
    b.startSync();
    await settle();

    expect(b.transactions.values.single.images, ['attachments/ok.jpg']);
  });

  test('a transaction saved by an older version keeps its photos', () async {
    final a = await phone('a');
    final old = transactionCodec.encode(expense('t1', 10))..remove('images');
    server.collection('transactions')['t1'] = old;
    await a.transactions.add(
      expense('t1', 10, images: ['attachments/receipt.jpg']),
    );
    a.startSync();
    await settle();

    expect(a.transactions.values.single.images, ['attachments/receipt.jpg']);
    expect(server.live('transactions')['t1']!['images'], [
      'attachments/receipt.jpg',
    ]);
  });

  test('settings follow the user: currency and finished setup', () async {
    final a = await phone('a');
    await a.currency.put('currency', eur);
    await a.flags.put('didAddFirstAccount', true);
    a.startSync();
    await settle();

    final b = await phone('b');
    b.startSync();
    await settle();

    expect(b.flags.get('didAddFirstAccount'), isTrue);
    expect((b.currency.get('currency') as Currency).code, 'EUR');
  });

  test('a new phone never overwrites the settings with its defaults', () async {
    final a = await phone('a');
    final b = await phone('b');
    a.startSync();
    b.startSync();
    await settle();
    // Nothing set anywhere: nothing uploaded.
    expect(server.live('settings'), isEmpty);

    await a.flags.put('didAddFirstAccount', true);
    await a.currency.put('currency', eur);
    await settle();

    expect(server.live('settings')['profile']!['didAddFirstAccount'], isTrue);
    expect(b.flags.get('didAddFirstAccount'), isTrue);
    expect(b.cloud.writes, isEmpty);
  });

  test('every model survives the trip to the cloud', () {
    final transfer = Transfer(
      id: 'tr',
      fromAccountId: 'a',
      toAccountId: 'b',
      fromCurrency: eur,
      toCurrency: Currency(code: 'USD', name: 'US Dollar'),
      amountFrom: 10,
      amountTo: 11.5,
      date: DateTime(2026, 10, 1, 8, 30),
      comment: 'rent share',
    );
    final budget = Budget(
      id: 'b',
      name: 'Food',
      amount: 300,
      currency: eur,
      period: BudgetPeriod.weekly,
      categoryIds: const ['food', 'coffee'],
      createdAt: DateTime(2026, 1, 2),
    );
    final reminder = Reminder(
      id: 'r',
      name: 'Pay rent',
      option: FrequencyOptions.monthly,
      date: DateTime(2026, 11, 1),
      time: const TimeOfDay(hour: 9, minute: 15),
      comment: 'before the 5th',
      isActive: true,
    );
    const category = Category(
      id: 'food',
      title: 'Food',
      iconName: 'food.svg',
      iconColor: Color(0xFF4CAF50),
      categoryType: TransactionType.expense,
    );

    void roundTrip<T>(SyncCodec<T> codec, T value) {
      final json = canonicalJson(codec.encode(value));
      expect(
        canonicalJson(codec.encode(codec.decode(codec.encode(value)))),
        json,
      );
    }

    roundTrip(transferCodec, transfer);
    roundTrip(budgetCodec, budget);
    roundTrip(reminderCodec, reminder);
    roundTrip(categoryCodec, category);
    roundTrip(accountCodec, mainAccount());
    roundTrip(transactionCodec, expense('t', 9.99));

    // Firestore may hand back 1000 for 1000.0 and keys in any order.
    expect(
      canonicalJson({'b': 1000.0, 'a': 1}),
      canonicalJson({'a': 1, 'b': 1000}),
    );
  });
}
