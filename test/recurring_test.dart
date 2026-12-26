// Reading StateNotifier.state from outside the class is fine in tests.
// ignore_for_file: invalid_use_of_protected_member

import 'package:matumizi/src/features/account/data/account_adapter.dart';
import 'package:matumizi/src/features/category/data/category_adapter.dart';
import 'package:matumizi/src/features/currency/data/currency_adapter.dart';
import 'package:matumizi/src/features/recurring/data/recurring_transaction_adapter.dart';
import 'package:matumizi/src/features/transaction/data/transaction_adapter.dart';
import 'dart:io';
import 'dart:typed_data';

import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/features/sync/data/planning_codecs.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/recurring/application/recurring_engine.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/recurring/presentation/recurring_screen.dart';
import 'package:matumizi/src/features/recurring/presentation/widgets/repeat_section.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:matumizi/src/features/transaction/data/transaction_type_adapter.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/utils/local_storage/adapters/color_adapter.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/recurring/presentation/recurring_controller.dart';
import 'package:matumizi/src/features/budget/application/budget_alert_service.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:hive/hive.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

RecurringTransaction series({
  RecurrenceFrequency frequency = RecurrenceFrequency.monthly,
  int interval = 1,
  DateTime? start,
  DateTime? end,
  DateTime? next,
  bool active = true,
  double amount = 800,
  TransactionType type = TransactionType.expense,
  String accountId = 'main',
}) => RecurringTransaction(
  id: 'rent',
  type: type,
  amountInAccountCurr: amount,
  accountId: accountId,
  accountCurrency: eur,
  categoryId: 'rent',
  comment: 'Rent',
  frequency: frequency,
  interval: interval,
  startDate: start ?? DateTime(2026, 1, 31, 9),
  endDate: end,
  nextDate: next,
  isActive: active,
);

void main() {
  group('occurrence dates', () {
    test('monthly on the 31st: short months, then back to the 31st', () {
      final s = series(start: DateTime(2026, 1, 31, 9));
      expect(
        [for (var i = 0; i < 4; i++) s.dateAt(i)],
        [
          DateTime(2026, 1, 31, 9),
          DateTime(2026, 2, 28, 9),
          DateTime(2026, 3, 31, 9),
          DateTime(2026, 4, 30, 9),
        ],
      );
      // Across the year end.
      expect(s.dateAt(11), DateTime(2026, 12, 31, 9));
      expect(s.dateAt(12), DateTime(2027, 1, 31, 9));
    });

    test('yearly on February 29th', () {
      final s = series(
        frequency: RecurrenceFrequency.yearly,
        start: DateTime(2028, 2, 29),
      );
      expect(s.dateAt(1), DateTime(2029, 2, 28));
      expect(s.dateAt(4), DateTime(2032, 2, 29));
    });

    test('every 2 weeks, every 3 days', () {
      final weekly = series(
        frequency: RecurrenceFrequency.weekly,
        interval: 2,
        start: DateTime(2026, 10, 1),
      );
      expect(weekly.dateAt(1), DateTime(2026, 10, 15));
      final daily = series(
        frequency: RecurrenceFrequency.daily,
        interval: 3,
        start: DateTime(2026, 10, 30),
      );
      expect(daily.dateAt(1), DateTime(2026, 11, 2));
    });

    test('next occurrence, end date, id', () {
      final s = series(start: DateTime(2026, 1, 5), end: DateTime(2026, 3, 5));
      expect(s.occurrenceAfter(DateTime(2026, 1, 5)), DateTime(2026, 2, 5));
      expect(s.endsBefore(DateTime(2026, 3, 5, 23)), isFalse);
      expect(s.endsBefore(DateTime(2026, 4, 5)), isTrue);
      expect(s.occurrenceId(DateTime(2026, 2, 5)), 'rent-20260205');
      expect(s.transactionOn(DateTime(2026, 2, 5)).recurringId, 'rent');
    });
  });

  group('RecurringEngine', () {
    late Box<RecurringTransaction> seriesBox;
    late Box<Transaction> transactionBox;
    late Box<Account> accountBox;
    late RecurringRepository recurring;
    late TransactionRepository transactions;
    late AccountRepository accounts;

    setUpAll(() {
      void register<T>(TypeAdapter<T> adapter) {
        if (!Hive.isAdapterRegistered(adapter.typeId)) {
          Hive.registerAdapter<T>(adapter);
        }
      }

      register(RecurringTransactionAdapter());
      register(TransactionAdapter());
      register(AccountAdapter());
      register(CategoryAdapter());
      register(CurrencyAdapter());
      register(ColorAdapter());
      register(TransactionTypeAdapter());
    });

    setUp(() async {
      final id = DateTime.now().microsecondsSinceEpoch;
      seriesBox = await Hive.openBox('s$id', bytes: Uint8List(0));
      transactionBox = await Hive.openBox('t$id', bytes: Uint8List(0));
      accountBox = await Hive.openBox('a$id', bytes: Uint8List(0));
      recurring = RecurringRepository(seriesBox);
      transactions = TransactionRepository(transactionBox);
      accounts = AccountRepository(accountBox);
      await accountBox.add(
        Account(
          id: 'main',
          name: 'Main',
          currency: eur,
          balance: 5000,
          iconName: 'wallet.svg',
          iconColor: Colors.blue,
        ),
      );
    });

    tearDown(() async {
      await seriesBox.close();
      await transactionBox.close();
      await accountBox.close();
    });

    RecurringEngine engine(DateTime now) => RecurringEngine(
      recurring: recurring,
      transactions: transactions,
      accounts: accounts,
      clock: () => now,
    );

    double balance() => accountBox.values.single.balance;

    test('catches up every missed occurrence, once', () async {
      // Started in January, app opened again mid-April: 4 rents.
      await recurring.save(series(start: DateTime(2026, 1, 5, 9)));

      expect(await engine(DateTime(2026, 4, 15)).run(), 4);
      expect(transactionBox.values.map((t) => t.id), [
        'rent-20260105',
        'rent-20260205',
        'rent-20260305',
        'rent-20260405',
      ]);
      expect(balance(), 5000 - 4 * 800);
      expect(recurring.getById('rent')!.nextDue, DateTime(2026, 5, 5, 9));

      // Running again changes nothing.
      expect(await engine(DateTime(2026, 4, 15)).run(), 0);
      expect(balance(), 5000 - 4 * 800);
    });

    test(
      'an occurrence already synced from another phone is skipped',
      () async {
        await recurring.save(series(start: DateTime(2026, 1, 5, 9)));
        // The other phone created January's rent (and its balance change
        // arrives with the sync's recomputation, not from here).
        await transactions.saveTransaction(
          series().transactionOn(DateTime(2026, 1, 5, 9)),
        );

        expect(await engine(DateTime(2026, 1, 20)).run(), 0);
        expect(transactionBox.length, 1);
        expect(balance(), 5000);
      },
    );

    test('paused, ended, or without account: nothing is created', () async {
      await recurring.save(series(active: false, start: DateTime(2026, 1, 5)));
      expect(await engine(DateTime(2026, 6, 1)).run(), 0);

      await seriesBox.clear();
      await recurring.save(
        series(start: DateTime(2026, 1, 5), end: DateTime(2026, 2, 10)),
      );
      expect(await engine(DateTime(2026, 6, 1)).run(), 2);

      await seriesBox.clear();
      await recurring.save(series(accountId: 'gone'));
      expect(await engine(DateTime(2026, 6, 1)).run(), 0);
    });

    test('income adds to the balance', () async {
      await recurring.save(
        series(
          type: TransactionType.income,
          amount: 2500,
          start: DateTime(2026, 10, 1),
        ),
      );
      await engine(DateTime(2026, 10, 2)).run();
      expect(balance(), 7500);
    });

    test('"Repeat monthly" on a new transaction starts a series', () async {
      final dir = await Directory.systemTemp.createTemp('recurring_save');
      addTearDown(() => dir.delete(recursive: true));
      final engine = _CountingEngine(
        recurring: recurring,
        transactions: transactions,
        accounts: accounts,
      );
      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(transactions),
          accountsRepositoryProvider.overrideWithValue(accounts),
          attachmentRepositoryProvider.overrideWithValue(
            AttachmentRepository(dir),
          ),
          idGeneratorProvider.overrideWithValue(() => 'salary'),
          recurringRepositoryProvider.overrideWithValue(recurring),
          recurringEngineProvider.overrideWithValue(engine),
          budgetAlertServiceProvider.overrideWithValue(
            BudgetAlertService(
              budgets: () => const [],
              rates: () => const {},
              notify: (_) async {},
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      // Auto-disposed otherwise: nothing else listens to it here.
      container.listen(transactionSaveProvider, (_, _) {});
      final notifier = container.read(transactionSaveProvider.notifier);

      await notifier.saveTransaction(
        TransactionFormData(
          amount: 2500,
          account: accountBox.values.single,
          category: const Category(
            id: 'salary',
            title: 'Salary',
            iconName: 'salary.svg',
            iconColor: Colors.purple,
            categoryType: TransactionType.income,
          ),
          date: DateTime(2026, 10, 25, 8),
          transactionType: TransactionType.income,
          repeat: RecurrenceFrequency.monthly,
        ),
      );

      expect(notifier.state.hasError, isFalse, reason: '${notifier.state}');
      final first = transactionBox.values.single;
      expect(first.id, 'salary-20261025');
      expect(first.recurringId, 'salary');
      expect(balance(), 7500);

      final created = recurring.getById('salary')!;
      expect(created.frequency, RecurrenceFrequency.monthly);
      // The first occurrence is the transaction itself.
      expect(created.nextDue, DateTime(2026, 11, 25, 8));
      expect(engine.runs, 1);
    });

    test('editing the rule restarts it from the next occurrence', () async {
      await recurring.save(series(next: DateTime(2026, 5, 31, 9)));
      final container = ProviderContainer(
        overrides: [
          recurringRepositoryProvider.overrideWithValue(recurring),
          recurringEngineProvider.overrideWithValue(null),
        ],
      );
      addTearDown(container.dispose);
      container.listen(recurringControllerProvider, (_, _) {});

      final saved = await container
          .read(recurringControllerProvider.notifier)
          .updateSeries(
            recurring.getById('rent')!,
            amount: 900,
            endDate: null,
            isActive: true,
            frequency: RecurrenceFrequency.weekly,
            interval: 2,
          );

      expect(saved, isTrue);
      final updated = recurring.getById('rent')!;
      expect(updated.amountInAccountCurr, 900);
      expect(updated.frequency, RecurrenceFrequency.weekly);
      expect(updated.interval, 2);
      // Occurrences already created keep their dates.
      expect(updated.startDate, DateTime(2026, 5, 31, 9));
      expect(updated.nextDue, DateTime(2026, 5, 31, 9));
    });
  });

  test('a series survives the trip to the cloud', () {
    final s = series(end: DateTime(2027, 1, 1), next: DateTime(2026, 5, 31));
    final json = canonicalJson(recurringCodec.encode(s));
    expect(
      canonicalJson(
        recurringCodec.encode(recurringCodec.decode(recurringCodec.encode(s))),
      ),
      json,
    );
  });

  group('screens', () {
    Widget app(Widget home, {List<RecurringTransaction> list = const []}) =>
        ProviderScope(
          overrides: [
            recurringListProvider.overrideWith((ref) => Stream.value(list)),
            categoriesListProvider.overrideWith(
              (ref) => Stream.value(const [
                Category(
                  id: 'rent',
                  title: 'House Rent',
                  iconName: AppAssets.rentHouse,
                  iconColor: Colors.brown,
                  categoryType: TransactionType.expense,
                ),
              ]),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: home),
          ),
        );

    testWidgets(
      'repeat: off by default, opens on a frequency and the next date',
      (tester) async {
        RecurrenceFrequency? chosen;
        await tester.pumpWidget(
          app(
            StatefulBuilder(
              builder: (context, setState) => RepeatSection(
                selected: chosen,
                date: DateTime(2027, 1, 31),
                onChanged: (f) => setState(() => chosen = f),
              ),
            ),
          ),
        );
        expect(find.text('Just this once'), findsOneWidget);
        expect(find.textContaining('automatically'), findsNothing);

        // Switched on: monthly, the next one a month later (end of February).
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();
        expect(chosen, RecurrenceFrequency.monthly);
        expect(find.text('Next: Feb 28, 2027'), findsOneWidget);
        expect(find.textContaining('automatically'), findsOneWidget);

        await tester.tap(find.text('Weekly').last);
        await tester.pumpAndSettle();
        expect(chosen, RecurrenceFrequency.weekly);
        expect(find.text('Next: Feb 7, 2027'), findsOneWidget);

        // Off again from anywhere on the title row.
        await tester.tap(find.text('Repeat'));
        await tester.pumpAndSettle();
        expect(chosen, isNull);
        expect(find.text('Just this once'), findsOneWidget);
      },
    );

    testWidgets('the list shows the rule, the next date and the state', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const RecurringScreen(),
          list: [
            series(start: DateTime(2026, 1, 5), next: DateTime(2026, 11, 5)),
            series(
              frequency: RecurrenceFrequency.weekly,
              interval: 2,
              active: false,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // The rule, then its state on a line of its own.
      expect(find.text('Every month'), findsOneWidget);
      expect(find.text('Next: Nov 5, 2026'), findsOneWidget);
      expect(find.text('Every 2 weeks'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('- € 800.00'), findsNWidgets(2));
    });

    testWidgets('empty state explains how to create one', (tester) async {
      await tester.pumpWidget(app(const RecurringScreen()));
      await tester.pumpAndSettle();
      expect(find.text('No recurring transactions'), findsOneWidget);
    });
  });
}

/// Counts the runs triggered by saving a new series.
class _CountingEngine extends RecurringEngine {
  _CountingEngine({
    required super.recurring,
    required super.transactions,
    required super.accounts,
  });

  var runs = 0;

  @override
  Future<int> run() async {
    runs++;
    return 0;
  }
}
