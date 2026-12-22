import 'package:matumizi/src/features/transaction/domain/transaction_csv.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/l10n.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

final lunch = Transaction(
  id: '1',
  categoryId: 'food',
  type: TransactionType.expense,
  date: DateTime(2026, 10, 20, 12, 30),
  accountId: 'main',
  accountCurrency: usd,
  // Paid 10 EUR, cost 11.50 USD.
  transactionCurrency: eur,
  amountInTransactionCurr: 10,
  amountInAccountCurr: 11.5,
  comment: 'Lunch, with "Sam"',
);

final salary = Transaction(
  id: '2',
  categoryId: 'salary',
  type: TransactionType.income,
  date: DateTime(2026, 10, 1, 8),
  accountId: 'main',
  accountCurrency: usd,
  amountInAccountCurr: 2500,
  recurringId: 'salary',
);

TransactionCsv csv(String language) => TransactionCsv(
  l10n: language == 'fr' ? fr : en,
  languageCode: language,
  categoryTitle: (id) => {'food': 'Food', 'salary': 'Salary'}[id] ?? '',
  accountName: (_) => 'Main',
);

List<String> lines(String text) => text.substring(1).split('\r\n');

void main() {
  test('English: commas, decimal point, signed amounts', () {
    final text = csv('en').build([lunch, salary]);

    expect(text.startsWith('﻿'), isTrue, reason: 'UTF-8 BOM for Excel');
    expect(lines(text), [
      'Date,Time,Type,Category,Account,Amount,Currency,Original amount,'
          'Original currency,Note,Recurring',
      '2026-10-20,12:30,Expense,Food,Main,-11.50,USD,10.00,EUR,'
          '"Lunch, with ""Sam""",',
      '2026-10-01,08:00,Income,Salary,Main,2500.00,USD,,,,Yes',
    ]);
  });

  test('French: semicolons and decimal comma', () {
    final text = csv('fr').build([lunch, salary]);

    expect(lines(text), [
      'Date;Heure;Type;Catégorie;Compte;Montant;Devise;Montant d\'origine;'
          'Devise d\'origine;Note;Récurrente',
      // The comma in the note no longer needs quotes, the quotes still do.
      '2026-10-20;12:30;Dépense;Food;Main;-11,50;USD;10,00;EUR;'
          '"Lunch, with ""Sam""";',
      '2026-10-01;08:00;Revenu;Salary;Main;2500,00;USD;;;;Oui',
    ]);
  });

  test('a note starting like a formula stays text', () {
    final risky = Transaction(
      id: '3',
      categoryId: 'food',
      type: TransactionType.expense,
      date: DateTime(2026, 10, 2),
      accountId: 'main',
      accountCurrency: usd,
      amountInAccountCurr: 1,
      comment: '=HYPERLINK("http://evil")',
    );
    final row = lines(csv('en').build([risky]))[1];
    expect(row, contains('"\'=HYPERLINK(""http://evil"")"'));
  });

  test('a note on several lines stays in one cell', () {
    final multi = Transaction(
      id: '4',
      categoryId: 'food',
      type: TransactionType.expense,
      date: DateTime(2026, 10, 2),
      accountId: 'main',
      accountCurrency: usd,
      amountInAccountCurr: 1,
      comment: 'line 1\nline 2',
    );
    expect(csv('en').build([multi]), contains('"line 1\nline 2"'));
  });
}
