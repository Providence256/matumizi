import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/presentation/budget_form_data.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

Budget budget({
  BudgetPeriod period = BudgetPeriod.monthly,
  double amount = 100,
  List<String> categoryIds = const [],
}) => Budget(
  id: 'b',
  name: 'Test',
  amount: amount,
  currency: usd,
  period: period,
  categoryIds: categoryIds,
  createdAt: DateTime(2026),
);

Transaction tx(
  DateTime date,
  double amount, {
  TransactionType type = TransactionType.expense,
  String category = 'food',
  Currency? currency,
}) => Transaction(
  id: '$date$amount',
  categoryId: category,
  type: type,
  date: date,
  accountId: 'acc',
  accountCurrency: currency ?? usd,
  amountInAccountCurr: amount,
);

/// USD as is, EUR at 1 EUR = 2 USD, anything else unconvertible.
double? toUsd(Transaction t) => switch (t.accountCurrency.code) {
  'USD' => t.amountInAccountCurr,
  'EUR' => t.amountInAccountCurr * 2,
  _ => null,
};

BudgetProgress progress(Budget b, List<Transaction> txs, DateTime now) =>
    BudgetProgress.compute(
      budget: b,
      transactions: txs,
      now: now,
      toBudgetCurrency: toUsd,
    );

void main() {
  // Wednesday 21 October 2026, 15:00.
  final now = DateTime(2026, 10, 21, 15);

  group('BudgetPeriod.rangeFor', () {
    test('daily is today', () {
      final r = BudgetPeriod.daily.rangeFor(now);
      expect(r.start, DateTime(2026, 10, 21));
      expect(r.end, DateTime(2026, 10, 22));
    });

    test('weekly runs Monday to Sunday', () {
      final r = BudgetPeriod.weekly.rangeFor(now);
      expect(r.start, DateTime(2026, 10, 19));
      expect(r.start.weekday, DateTime.monday);
      expect(r.end, DateTime(2026, 10, 26));
    });

    test('weekly on a Sunday still belongs to the week that began Monday', () {
      final r = BudgetPeriod.weekly.rangeFor(DateTime(2026, 10, 25, 22));
      expect(r.start, DateTime(2026, 10, 19));
    });

    test('weekly crossing a year boundary', () {
      // Thursday 1 January 2026.
      final r = BudgetPeriod.weekly.rangeFor(DateTime(2026, 1, 1));
      expect(r.start, DateTime(2025, 12, 29));
      expect(r.end, DateTime(2026, 1, 5));
    });

    test('monthly and yearly', () {
      final m = BudgetPeriod.monthly.rangeFor(now);
      expect((m.start, m.end), (DateTime(2026, 10), DateTime(2026, 11)));

      final dec = BudgetPeriod.monthly.rangeFor(DateTime(2026, 12, 31));
      expect(dec.end, DateTime(2027, 1));

      final y = BudgetPeriod.yearly.rangeFor(now);
      expect((y.start, y.end), (DateTime(2026), DateTime(2027)));
    });
  });

  group('BudgetProgress', () {
    test('counts only expenses inside the current period', () {
      final p = progress(budget(), [
        tx(DateTime(2026, 9, 30, 23, 59), 500), // previous month
        tx(DateTime(2026, 10, 1), 10),
        tx(DateTime(2026, 10, 21, 9), 20),
        tx(DateTime(2026, 10, 5), 999, type: TransactionType.income),
        tx(DateTime(2026, 11, 1), 500), // next month
      ], now);

      expect(p.spent, 30);
      expect(p.remaining, 70);
      expect(p.status, BudgetStatus.onTrack);
    });

    test('only the chosen categories count', () {
      final p = progress(budget(categoryIds: ['food', 'coffee']), [
        tx(DateTime(2026, 10, 2), 10, category: 'food'),
        tx(DateTime(2026, 10, 3), 5, category: 'coffee'),
        tx(DateTime(2026, 10, 4), 300, category: 'rent'),
      ], now);

      expect(p.spent, 15);
    });

    test('converts other currencies and reports the rest', () {
      final p = progress(budget(), [
        tx(DateTime(2026, 10, 2), 10, currency: eur),
        tx(
          DateTime(2026, 10, 3),
          50,
          currency: Currency(code: 'GBP', name: 'Pound'),
        ),
      ], now);

      expect(p.spent, 20);
      expect(p.unconvertedCount, 1);
    });

    test('status thresholds: 80% is a warning, above 100% is exceeded', () {
      expect(
        progress(budget(), [tx(DateTime(2026, 10, 2), 79.99)], now).status,
        BudgetStatus.onTrack,
      );
      expect(
        progress(budget(), [tx(DateTime(2026, 10, 2), 80)], now).status,
        BudgetStatus.warning,
      );
      expect(
        progress(budget(), [tx(DateTime(2026, 10, 2), 100)], now).status,
        BudgetStatus.warning,
      );
      final over = progress(budget(), [tx(DateTime(2026, 10, 2), 130)], now);
      expect(over.status, BudgetStatus.exceeded);
      expect(over.remaining, -30);
      expect(over.dailyAllowance(now), 0);
    });

    test('days left and daily allowance (today included)', () {
      final p = progress(budget(amount: 110), [], now);
      // 21 -> 31 October is 11 days.
      expect(p.daysLeft(now), 11);
      expect(p.dailyAllowance(now), 10);
    });

    test('days left is not cut by a daylight-saving change', () {
      // Run with TZ=Europe/Paris: clocks go back on 25 October 2026.
      final p = progress(budget(amount: 110), [], now);
      expect(p.daysLeft(now), 11);
    });

    test('elapsed fraction of a daily budget', () {
      final p = progress(budget(period: BudgetPeriod.daily), [], now);
      expect(p.elapsedFraction(now), closeTo(15 / 24, 1e-9));
    });
  });

  group('BudgetFormData', () {
    test('requires a name, an amount and a currency', () {
      expect(BudgetFormData(currency: usd).isValid, isFalse);
      expect(
        BudgetFormData(name: ' ', amount: 10, currency: usd).isValid,
        isFalse,
      );
      expect(
        BudgetFormData(name: 'Food', amount: 0, currency: usd).isValid,
        isFalse,
      );
      expect(BudgetFormData(name: 'Food', amount: 10).isValid, isFalse);
      expect(
        BudgetFormData(name: 'Food', amount: 10, currency: usd).isValid,
        isTrue,
      );
    });

    test('editing keeps the id and creation date', () {
      final original = budget();
      final edited = BudgetFormData.fromBudget(
        original,
      ).copyWith(amount: 250).toBudget(original.id, now: DateTime(2030));

      expect(edited.id, original.id);
      expect(edited.createdAt, original.createdAt);
      expect(edited.amount, 250);
    });
  });
}
