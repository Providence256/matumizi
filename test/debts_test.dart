import 'dart:typed_data';

import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/features/sync/data/planning_codecs.dart';
import 'package:matumizi/src/features/debts/data/debts_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/debts/presentation/add_debt_screen.dart';
import 'package:matumizi/src/features/debts/presentation/debt_details_screen.dart';
import 'package:matumizi/src/features/debts/presentation/debts_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:toastification/toastification.dart';

import 'helpers/hive_adapters.dart';
import 'helpers/l10n.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => eur;
}

Debt debt({
  String id = 'd1',
  DebtDirection direction = DebtDirection.lent,
  String person = 'Marie',
  double amount = 300,
  Currency? currency,
  DateTime? dueDate,
}) => Debt(
  id: id,
  direction: direction,
  person: person,
  amount: amount,
  currency: currency ?? eur,
  date: DateTime(2026, 10, 1),
  dueDate: dueDate,
  createdAt: DateTime(2026, 10, 1),
);

DebtPayment pay(String id, double amount, {String debtId = 'd1'}) =>
    DebtPayment(
      id: id,
      debtId: debtId,
      amount: amount,
      date: DateTime(2026, 10, int.parse(id.substring(1)) + 1),
    );

void main() {
  final now = DateTime(2026, 10, 21);

  group('DebtProgress', () {
    test('repayments reduce what is left, other debts ignored', () {
      final progress = DebtProgress(debt(), [
        pay('p1', 100),
        pay('p2', 50),
        pay('p3', 999, debtId: 'other'),
      ]);
      expect(progress.paid, 150);
      expect(progress.remaining, 150);
      expect(progress.ratio, 0.5);
      expect(progress.isSettled, isFalse);
      expect(progress.payments.map((p) => p.id), ['p2', 'p1']);
    });

    test('settled, overdue', () {
      expect(DebtProgress(debt(), [pay('p1', 300)]).isSettled, isTrue);

      final late = DebtProgress(debt(dueDate: DateTime(2026, 10, 15)), []);
      expect(late.isOverdue(now), isTrue);
      final paid = DebtProgress(debt(dueDate: DateTime(2026, 10, 15)), [
        pay('p1', 300),
      ]);
      expect(paid.isOverdue(now), isFalse);
    });

    test('totals stay per currency and per direction', () {
      final all = [
        DebtProgress(debt(id: 'a', amount: 100), []),
        DebtProgress(debt(id: 'b', amount: 50), [pay('p1', 20, debtId: 'b')]),
        DebtProgress(debt(id: 'c', amount: 40, currency: usd), []),
        DebtProgress(
          debt(id: 'd', amount: 70, direction: DebtDirection.borrowed),
          [],
        ),
        // Paid back: not counted.
        DebtProgress(debt(id: 'e', amount: 10), [pay('p1', 10, debtId: 'e')]),
      ];
      expect(remainingByCurrency(all, DebtDirection.lent), {
        'EUR': 130,
        'USD': 40,
      });
      expect(remainingByCurrency(all, DebtDirection.borrowed), {'EUR': 70});
    });
  });

  test('debts survive the trip to the cloud', () {
    void roundTrip<T>(dynamic codec, T value) {
      final json = canonicalJson(codec.encode(value));
      expect(
        canonicalJson(codec.encode(codec.decode(codec.encode(value)))),
        json,
      );
    }

    roundTrip(debtCodec, debt());
    roundTrip(
      debtCodec,
      debt(
        direction: DebtDirection.borrowed,
        dueDate: DateTime(2026, 12, 1),
      ).copyWith(note: () => 'concert tickets'),
    );
    roundTrip(debtPaymentCodec, pay('p1', 12.5));
  });

  group('with Hive', () {
    late Box<Debt> debts;
    late Box<DebtPayment> payments;
    late DebtsRepository repository;

    setUpAll(registerAdapters);

    setUp(() async {
      final id = DateTime.now().microsecondsSinceEpoch;
      debts = await Hive.openBox('d$id', bytes: Uint8List(0));
      payments = await Hive.openBox('p$id', bytes: Uint8List(0));
      repository = DebtsRepository(debts, payments);
    });

    tearDown(() async {
      await debts.close();
      await payments.close();
    });

    test('edits in place and deletes a debt with its repayments', () async {
      await repository.saveDebt(debt());
      await repository.saveDebt(debt(id: 'd2', person: 'Paul'));
      await repository.addPayment(pay('p1', 100));
      await repository.addPayment(pay('p2', 5, debtId: 'd2'));

      await repository.saveDebt(debt().copyWith(amount: 400));
      expect(debts.length, 2);
      expect(repository.getById('d1')!.remaining, 300);

      await repository.deleteDebt('d1');
      expect(repository.getById('d1'), isNull);
      expect(payments.values.map((p) => p.id), ['p2']);
    });

    Widget app(Widget home, {Locale? locale}) {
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
          debtsRepositoryProvider.overrideWithValue(repository),
        ],
        child: ToastificationWrapper(
          child: MaterialApp.router(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('records money borrowed, with validation', (tester) async {
      await tester.pumpWidget(
        app(const AddDebtScreen(direction: DebtDirection.borrowed)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(en.newDebt).last);
      await tester.pump();
      expect(find.text(en.errorNameRequired), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Paul');
      await tester.enterText(find.byType(TextField).at(1), '45,50');
      await tester.tap(find.text(en.newDebt).last);
      await settle(tester);

      final saved = debts.values.single;
      expect(saved.person, 'Paul');
      expect(saved.amount, 45.5);
      expect(saved.direction, DebtDirection.borrowed);
      expect(saved.currency, eur);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('repays in parts, then marks as paid back', (tester) async {
      await tester.runAsync(() => repository.saveDebt(debt()));
      await tester.pumpWidget(app(const DebtDetailsScreen(debtId: 'd1')));
      await settle(tester);
      expect(find.text(en.debtOwesYou('Marie')), findsOneWidget);

      await tester.tap(find.text(en.recordRepayment));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '500');
      await tester.tap(find.text(en.save));
      await tester.pump();
      expect(find.text(en.errorRepayTooMuch), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), '100');
      await tester.tap(find.text(en.save));
      await settle(tester);
      expect(repository.getById('d1')!.remaining, 200);

      await tester.tap(find.text(en.settleDebt));
      await settle(tester);
      expect(repository.getById('d1')!.isSettled, isTrue);
      expect(find.text(en.recordRepayment), findsNothing);
    });

    testWidgets('French, small phone: both tabs fit', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await repository.saveDebt(
          debt(
            person: 'Jean-Baptiste Delacroix-Fontaine',
            amount: 1234567.89,
            dueDate: DateTime(2026, 1, 1),
          ),
        );
        await repository.saveDebt(
          debt(id: 'd2', direction: DebtDirection.borrowed, amount: 20),
        );
      });

      await tester.pumpWidget(
        app(const DebtsScreen(), locale: const Locale('fr')),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Jean-Baptiste Delacroix-Fontaine'), findsOneWidget);

      await tester.tap(find.text(fr.debtsBorrowed));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(fr.glanceToPay), findsOneWidget);
    });
  });
}
