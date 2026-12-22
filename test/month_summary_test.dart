import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/overview/domain/month_summary.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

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

/// USD stays as is, EUR is converted at 1 EUR = 2 USD, anything else fails.
double? toUsd(Transaction t) => switch (t.accountCurrency.code) {
  'USD' => t.amountInAccountCurr,
  'EUR' => t.amountInAccountCurr * 2,
  _ => null,
};

void main() {
  final october = DateTime(2026, 10);

  test('only counts transactions of the requested month', () {
    final summary = MonthSummary.compute(
      month: october,
      toDefaultCurrency: toUsd,
      transactions: [
        tx(DateTime(2026, 9, 30, 23, 59), 1000),
        tx(DateTime(2026, 10, 1), 10),
        tx(DateTime(2026, 10, 31, 23, 59), 20),
        tx(DateTime(2026, 11, 1), 1000),
        tx(DateTime(2025, 10, 15), 1000),
      ],
    );

    expect(summary.expense, 30);
    expect(summary.income, 0);
  });

  test('splits income and expenses into 7-day buckets', () {
    final summary = MonthSummary.compute(
      month: october,
      toDefaultCurrency: toUsd,
      transactions: [
        tx(DateTime(2026, 10, 7), 5),
        tx(DateTime(2026, 10, 8), 7),
        tx(DateTime(2026, 10, 31), 3),
        tx(DateTime(2026, 10, 20), 100, type: TransactionType.income),
      ],
    );

    expect(summary.weeklyExpense, [5, 7, 0, 0, 3]);
    expect(summary.weeklyIncome, [0, 0, 100, 0, 0]);
    expect(summary.weekLabels, ['1-7', '8-14', '15-21', '22-28', '29-31']);
    expect(summary.net, 85);
  });

  test('February of a non-leap year has 4 buckets', () {
    final summary = MonthSummary.compute(
      month: DateTime(2026, 2),
      toDefaultCurrency: toUsd,
      transactions: const [],
    );

    expect(summary.weekLabels, ['1-7', '8-14', '15-21', '22-28']);
    expect(summary.isEmpty, isTrue);
  });

  test('converts currencies and reports what it cannot convert', () {
    final gbp = Currency(code: 'GBP', name: 'Pound');
    final summary = MonthSummary.compute(
      month: october,
      toDefaultCurrency: toUsd,
      transactions: [
        tx(DateTime(2026, 10, 2), 10, currency: eur),
        tx(DateTime(2026, 10, 3), 50, currency: gbp),
      ],
    );

    expect(summary.expense, 20);
    expect(summary.unconvertedCount, 1);
  });

  test('groups by category, biggest first, with shares', () {
    final summary = MonthSummary.compute(
      month: october,
      toDefaultCurrency: toUsd,
      transactions: [
        tx(DateTime(2026, 10, 2), 10, category: 'food'),
        tx(DateTime(2026, 10, 3), 30, category: 'rent'),
        tx(DateTime(2026, 10, 4), 10, category: 'food'),
      ],
    );

    final byCategory = summary.expenseByCategory;
    expect(byCategory.map((c) => c.categoryId), ['rent', 'food']);
    expect(byCategory.first.amount, 30);
    expect(byCategory.first.share, closeTo(0.6, 1e-9));
    expect(byCategory.last.share, closeTo(0.4, 1e-9));
  });

  test('MoneyFormat uses the symbol, or the code when there is none', () {
    expect(MoneyFormat.format(1234.5, usd), '\$ 1,234.50');
    expect(
      MoneyFormat.format(3, Currency(code: 'XOF', name: 'CFA')),
      'XOF 3.00',
    );
    expect(MoneyFormat.compact(2500, usd), '\$2.5K');
  });
}
