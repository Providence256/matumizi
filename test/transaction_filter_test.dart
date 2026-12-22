import 'package:matumizi/src/features/transaction/domain/transaction_filter.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

Transaction tx(
  String id,
  DateTime date, {
  double amount = 10,
  TransactionType type = TransactionType.expense,
  String account = 'main',
  String category = 'food',
  String? comment,
}) => Transaction(
  id: id,
  categoryId: category,
  type: type,
  date: date,
  accountId: account,
  accountCurrency: usd,
  amountInAccountCurr: amount,
  comment: comment,
);

void main() {
  final now = DateTime(2026, 10, 21, 12);
  const titles = {'food': 'Food', 'salary': 'Salary', 'rent': 'House Rent'};

  final transactions = [
    tx('a', DateTime(2026, 10, 20, 9), comment: 'Lunch with Sam'),
    tx('b', DateTime(2026, 10, 20, 18), amount: 1250.5, category: 'rent'),
    tx(
      'c',
      DateTime(2026, 10, 1),
      type: TransactionType.income,
      category: 'salary',
      account: 'bank',
      amount: 3000,
    ),
    tx('d', DateTime(2026, 9, 15), account: 'bank'),
    tx('e', DateTime(2025, 12, 31)),
  ];

  List<String> ids(TransactionFilter filter) => filter
      .apply(transactions, now: now, categoryTitle: (id) => titles[id] ?? '')
      .map((t) => t.id)
      .toList();

  test('no filter keeps everything, newest first', () {
    expect(ids(const TransactionFilter()), ['b', 'a', 'c', 'd', 'e']);
  });

  test('search looks at comment, category title and amount', () {
    expect(ids(const TransactionFilter(query: 'sam')), ['a']);
    expect(ids(const TransactionFilter(query: 'RENT')), ['b']);
    expect(ids(const TransactionFilter(query: '1250.5')), ['b']);
    expect(ids(const TransactionFilter(query: '  ')), hasLength(5));
  });

  test('type, account and category filters', () {
    expect(ids(const TransactionFilter(type: TransactionType.income)), ['c']);
    expect(ids(const TransactionFilter(accountIds: {'bank'})), ['c', 'd']);
    expect(ids(const TransactionFilter(categoryIds: {'food', 'rent'})), [
      'b',
      'a',
      'd',
      'e',
    ]);
  });

  test('periods', () {
    expect(ids(const TransactionFilter(period: FilterPeriod.thisMonth)), [
      'b',
      'a',
      'c',
    ]);
    expect(ids(const TransactionFilter(period: FilterPeriod.lastMonth)), ['d']);
    expect(ids(const TransactionFilter(period: FilterPeriod.thisYear)), [
      'b',
      'a',
      'c',
      'd',
    ]);
    // January: "last month" is December of the previous year.
    final lastMonth = FilterPeriod.lastMonth.rangeFor(DateTime(2026, 1, 10))!;
    expect(lastMonth.start, DateTime(2025, 12));
    expect(lastMonth.end, DateTime(2026, 1));
  });

  test('filters combine', () {
    const filter = TransactionFilter(
      type: TransactionType.expense,
      period: FilterPeriod.thisMonth,
      query: 'lunch',
    );
    expect(ids(filter), ['a']);
    expect(filter.activeCount, 2);
  });

  test('copyWith can reset the type to "all"', () {
    const filter = TransactionFilter(type: TransactionType.income);
    expect(filter.copyWith(type: () => null).type, isNull);
    expect(filter.copyWith(query: 'x').type, TransactionType.income);
  });

  test('groupByDay keeps order and splits on calendar days', () {
    final sorted = const TransactionFilter().apply(
      transactions,
      now: now,
      categoryTitle: (_) => '',
    );
    final groups = groupByDay(sorted);

    expect(groups.map((g) => g.day), [
      DateTime(2026, 10, 20),
      DateTime(2026, 10, 1),
      DateTime(2026, 9, 15),
      DateTime(2025, 12, 31),
    ]);
    expect(groups.first.transactions.map((t) => t.id), ['b', 'a']);
  });

  test('custom range includes both picked days entirely', () {
    final filter = TransactionFilter(
      period: FilterPeriod.custom,
      customRange: TransactionFilter.daysRange(
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 20),
      ),
    );
    // 'b' is at 18:00 on the last picked day; 'd' is in September.
    expect(ids(filter), ['b', 'a', 'c']);
    expect(filter.activeCount, 1);
  });
}
