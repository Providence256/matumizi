part of 'demo_seed.dart';

/// Two months of income and spending.
extension _DemoTransactions on DemoSeed {
  List<Transaction> _transactions(String Function(String title) category) {
    final l = _l10n;
    final t = _texts;
    // (category, account, amount, days ago, hour, note)
    final expenses = [
      (l.categoryFood, 'cash', 12000.0, 0, 13, t.lunch),
      (l.categoryGroceries, 'cash', 45000.0, 1, 10, t.market),
      (l.categoryTransport, 'mobile', 8000.0, 2, 8, null),
      (l.categoryCoffee, 'cash', 3500.0, 3, 9, null),
      (l.categoryPhoneBill, 'mobile', 15000.0, 5, 18, t.airtime),
      (l.categoryGroceries, 'bank', 62.5, 6, 17, t.supermarket),
      (l.categoryWaterBill, 'mobile', 25000.0, 9, 11, t.waterBill),
      (l.categoryHealthcare, 'cash', 30000.0, 11, 16, t.pharmacy),
      (l.categoryEducation, 'bank', 120.0, 15, 9, t.schoolFees),
      (l.categoryEntertainment, 'cash', 20000.0, 17, 20, t.cinema),
      (l.categoryGroceries, 'cash', 38000.0, 20, 10, t.market),
      (l.categoryTransport, 'mobile', 6500.0, 22, 8, null),
      (l.categoryFood, 'cash', 9000.0, 25, 13, t.lunch),
      (l.categoryGroceries, 'bank', 48.0, 33, 17, t.supermarket),
      (l.categoryPhoneBill, 'mobile', 15000.0, 36, 18, t.airtime),
      (l.categoryCoffee, 'cash', 3500.0, 40, 9, null),
      (l.categoryGroceries, 'cash', 52000.0, 44, 10, t.market),
      (l.categoryHealthcare, 'cash', 18000.0, 50, 15, t.pharmacy),
    ];
    // Paid on the 5th, this month (when past) and the month before.
    final rents = [
      for (final monthsAgo in [0, 1])
        if (_since(5, monthsAgo: monthsAgo) >= 0)
          _since(5, monthsAgo: monthsAgo),
    ];
    final salaries = [_since(1), _since(1, monthsAgo: 1)];

    final currencyOf = {for (final a in _accounts) a.id: a.currency};
    Transaction make(
      String id,
      String title,
      TransactionType type,
      String accountId,
      double amount,
      int daysAgo,
      int hour,
      String? note,
    ) => Transaction(
      id: id,
      categoryId: category(title),
      type: type,
      date: _day(daysAgo, hour),
      accountId: accountId,
      accountCurrency: currencyOf[accountId]!,
      amountInAccountCurr: amount,
      comment: note,
    );

    return [
      for (final (i, (title, account, amount, daysAgo, hour, note))
          in expenses.indexed)
        make(
          'demo-e$i',
          title,
          TransactionType.expense,
          account,
          amount,
          daysAgo,
          hour,
          note,
        ),
      for (final (i, daysAgo) in rents.indexed)
        make(
          'demo-rent$i',
          l.categoryHouseRent,
          TransactionType.expense,
          'bank',
          300,
          daysAgo,
          9,
          t.rent,
        ),
      for (final (i, daysAgo) in salaries.indexed)
        make(
          'demo-salary$i',
          l.categorySalary,
          TransactionType.income,
          'bank',
          850,
          daysAgo,
          8,
          t.salary,
        ),
      make(
        'demo-freelance',
        l.categoryFreelancing,
        TransactionType.income,
        'bank',
        180,
        12,
        19,
        t.website,
      ),
    ];
  }
}
