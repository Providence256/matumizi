import 'package:matumizi/src/features/budget/application/budget_alert_service.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/domain/budget_alerts.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/l10n.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
final now = DateTime(2026, 10, 21, 12);

Budget budget(String id, double amount, {List<String> categories = const []}) =>
    Budget(
      id: id,
      name: id,
      amount: amount,
      currency: usd,
      period: BudgetPeriod.monthly,
      categoryIds: categories,
      createdAt: DateTime(2026),
    );

Transaction expense(
  String id,
  double amount, {
  String category = 'food',
  Currency? currency,
}) => Transaction(
  id: id,
  categoryId: category,
  type: TransactionType.expense,
  date: DateTime(2026, 10, 10),
  accountId: 'acc',
  accountCurrency: currency ?? usd,
  amountInAccountCurr: amount,
);

List<String> alertsFor(
  List<Budget> budgets,
  List<Transaction> before,
  List<Transaction> after,
) =>
    findBudgetAlerts(
          budgets: budgets,
          before: before,
          after: after,
          now: now,
          convert: (t, to) => t.accountCurrency.code == to.code
              ? t.amountInAccountCurr
              : (t.accountCurrency.code == 'EUR'
                    ? t.amountInAccountCurr * 2
                    : null),
        )
        .map((a) => '${a.budget.id}:${a.isExceeded ? 'exceeded' : 'warning'}')
        .toList();

void main() {
  final food = budget('food', 100, categories: ['food']);
  final all = budget('all', 1000);

  test('alerts when crossing 80%', () {
    final before = [expense('1', 70)];
    expect(alertsFor([food], before, [...before, expense('2', 15)]), [
      'food:warning',
    ]);
  });

  test('alerts when going over the limit, even from warning', () {
    final before = [expense('1', 90)];
    expect(alertsFor([food], before, [...before, expense('2', 20)]), [
      'food:exceeded',
    ]);
  });

  test('jumping straight past 100% gives a single "exceeded" alert', () {
    expect(alertsFor([food], [], [expense('1', 150)]), ['food:exceeded']);
  });

  test('no repeat while staying at the same level', () {
    final before = [expense('1', 120)];
    expect(alertsFor([food], before, [...before, expense('2', 5)]), isEmpty);

    final warning = [expense('1', 82)];
    expect(alertsFor([food], warning, [...warning, expense('2', 3)]), isEmpty);
  });

  test('other categories and income do not trigger', () {
    expect(
      alertsFor([food], [], [expense('1', 500, category: 'rent')]),
      isEmpty,
    );
    expect(
      alertsFor(
        [food],
        [],
        [
          Transaction(
            id: 'i',
            categoryId: 'food',
            type: TransactionType.income,
            date: DateTime(2026, 10, 10),
            accountId: 'acc',
            accountCurrency: usd,
            amountInAccountCurr: 500,
          ),
        ],
      ),
      isEmpty,
    );
  });

  test('each budget is checked independently', () {
    expect(alertsFor([food, all], [], [expense('1', 850)]), [
      'food:exceeded',
      'all:warning',
    ]);
  });

  test('converts other currencies (40 EUR = 80 USD here)', () {
    expect(alertsFor([food], [], [expense('1', 40, currency: eur)]), [
      'food:warning',
    ]);
  });

  test('messages', () {
    final alerts = findBudgetAlerts(
      budgets: [food],
      before: const [],
      after: [expense('1', 112.5)],
      now: now,
      convert: (t, _) => t.amountInAccountCurr,
    );
    expect(alerts.single.title(en), 'Budget exceeded: food');
    expect(
      alerts.single.body(en),
      'You are \$ 12.50 over your \$ 100.00 limit this month.',
    );

    final warning = findBudgetAlerts(
      budgets: [food],
      before: const [],
      after: [expense('1', 85)],
      now: now,
      convert: (t, _) => t.amountInAccountCurr,
    ).single;
    expect(warning.title(en), 'Budget almost used: food');
    expect(warning.body(en), 'You have used 85% this month. \$ 15.00 left.');
  });

  group('BudgetAlertService', () {
    test('notifies each alert', () async {
      final notified = <String>[];
      final service = BudgetAlertService(
        budgets: () => [food],
        rates: () => const {},
        notify: (alert) async => notified.add(alert.title(en)),
        clock: () => now,
      );

      await service.check(before: const [], after: [expense('1', 90)]);
      expect(notified, ['Budget almost used: food']);
    });

    test('never throws, even if notifying fails', () async {
      final service = BudgetAlertService(
        budgets: () => [food],
        rates: () => const {},
        notify: (_) async => throw Exception('no permission'),
        clock: () => now,
      );

      expect(
        await service.check(before: const [], after: [expense('1', 90)]),
        isEmpty,
      );
    });
  });
}
