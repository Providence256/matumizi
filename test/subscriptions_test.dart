import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/subscriptions/domain/payment_reminders.dart';
import 'package:matumizi/src/features/subscriptions/domain/subscription_costs.dart';
import 'package:matumizi/src/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'helpers/l10n.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => eur;
}

RecurringTransaction series(
  String name,
  double amount, {
  RecurrenceFrequency frequency = RecurrenceFrequency.monthly,
  int interval = 1,
  DateTime? next,
  TransactionType type = TransactionType.expense,
  bool active = true,
  DateTime? end,
  Currency? currency,
}) => RecurringTransaction(
  id: name,
  type: type,
  amountInAccountCurr: amount,
  accountId: 'main',
  accountCurrency: currency ?? eur,
  categoryId: 'none',
  comment: name,
  frequency: frequency,
  interval: interval,
  startDate: DateTime(2026, 1, 25, 9),
  nextDate: next ?? DateTime(2026, 10, 25, 9),
  endDate: end,
  isActive: active,
);

void main() {
  final now = DateTime(2026, 10, 21, 12);

  group('costs', () {
    test('monthly equivalent of each frequency', () {
      expect(monthlyCost(series('n', 15.99)), 15.99);
      expect(
        monthlyCost(series('g', 10, frequency: RecurrenceFrequency.weekly)),
        43.33,
      );
      expect(
        monthlyCost(series('a', 120, frequency: RecurrenceFrequency.yearly)),
        10,
      );
      expect(monthlyCost(series('w', 50, interval: 2)), 25);
    });

    test('only running expenses, the next charge first', () {
      final all = [
        series('later', 5, next: DateTime(2026, 11, 3)),
        series('salary', 2000, type: TransactionType.income),
        series('paused', 9, active: false),
        series('ended', 9, end: DateTime(2026, 9, 1)),
        series('soon', 7, next: DateTime(2026, 10, 22)),
      ];
      expect(upcomingSubscriptions(all).map((s) => s.id), ['soon', 'later']);
      expect(daysUntil(all.last, now), 1);
    });

    test('total in one currency; no rate, not counted', () {
      final total = monthlyTotal([
        series('n', 15.99),
        series('s', 10, currency: usd),
      ], (s, amount) => s.accountCurrency.code == 'EUR' ? amount : null);
      expect(total.monthly, 15.99);
      expect(total.unconverted, 1);
    });
  });

  group('reminders', () {
    test('the evening before each charge, and on a debt due date', () {
      final reminders = plannedPaymentReminders(
        series: [series('Netflix', 15.99)],
        debts: [
          DebtProgress(
            Debt(
              id: 'd',
              direction: DebtDirection.lent,
              person: 'Marie',
              amount: 50,
              currency: eur,
              date: DateTime(2026, 10, 1),
              dueDate: DateTime(2026, 10, 30),
              createdAt: DateTime(2026, 10, 1),
            ),
            const [],
          ),
        ],
        nameOf: (s) => s.comment!,
        l10n: fr,
        now: now,
      );

      final first = reminders.first;
      expect(first.kind, PaymentReminderKind.subscription);
      expect(first.at, DateTime(2026, 10, 24, subscriptionReminderHour));
      expect(first.title, fr.subscriptionReminderTitle('Netflix'));

      final debt = reminders.firstWhere(
        (r) => r.kind == PaymentReminderKind.debt,
      );
      expect(debt.at, DateTime(2026, 10, 30, debtReminderHour));
      expect(debt.body, contains('Marie'));

      // Next charges too (Nov 25, Dec 25), within 60 days.
      expect(
        reminders.where((r) => r.kind == PaymentReminderKind.subscription),
        hasLength(2),
      );
      // Same charge, same key: rescheduling replaces, never duplicates.
      expect(reminders.map((r) => r.key).toSet(), hasLength(reminders.length));
    });

    test('nothing in the past, nothing for paid-back debts, at most 40', () {
      final reminders = plannedPaymentReminders(
        series: [
          // Charged tomorrow morning: this evening's reminder still comes.
          series('tomorrow', 5, next: DateTime(2026, 10, 22, 9)),
          // Charged today: its reminder was yesterday.
          series('today', 5, next: DateTime(2026, 10, 21, 9)),
          for (var i = 0; i < 60; i++)
            series(
              'daily$i',
              1,
              frequency: RecurrenceFrequency.daily,
              next: DateTime(2026, 10, 23),
            ),
        ],
        debts: const [],
        nameOf: (s) => s.comment!,
        l10n: en,
        now: now,
      );
      expect(reminders, hasLength(maxPaymentReminders));
      expect(reminders.every((r) => r.at.isAfter(now)), isTrue);
      expect(reminders.first.title, en.subscriptionReminderTitle('tomorrow'));
    });
  });

  testWidgets('French, small phone: totals and next charges', (tester) async {
    // As MyApp does for the chosen language: amounts as "25,99 €".
    Intl.defaultLocale = 'fr';
    addTearDown(() => Intl.defaultLocale = null);
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SubscriptionsScreen()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataStoreProvider.overrideWithValue(FakeDataStore()),
          recurringListProvider.overrideWith(
            (ref) => Stream.value([
              series(
                'Abonnement de streaming familial premium',
                15.99,
                next: DateTime.now().add(const Duration(days: 1)),
              ),
              series(
                'Assurance habitation',
                120,
                frequency: RecurrenceFrequency.yearly,
                next: DateTime.now().add(const Duration(days: 40)),
              ),
              series('Salle de sport', 30, active: false),
            ]),
          ),
          categoriesListProvider.overrideWith((ref) => Stream.value(const [])),
          exchangeRatesProvider.overrideWith(
            (ref, base) async => ExchangeRates(
              base: 'EUR',
              rates: {'EUR': 1},
              nextUpdateUnix: 4102444800,
            ),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // 15,99 + 120 / 12, the paused gym not counted.
    expect(find.textContaining('25,99'), findsOneWidget);
    expect(find.textContaining(fr.subscriptionsActive(2)), findsOneWidget);
    expect(find.textContaining(fr.chargeTomorrow), findsOneWidget);
    expect(find.text(fr.subscriptionsPaused), findsOneWidget);
  });
}
