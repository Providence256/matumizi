import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:intl/intl.dart';

/// Transactions as a CSV file that opens correctly in Excel, Numbers and
/// Google Sheets.
///
/// French spreadsheets expect `;` between columns and a decimal comma;
/// English ones `,` and a decimal point. A UTF-8 byte order mark makes Excel
/// read accents correctly.
class TransactionCsv {
  TransactionCsv({
    required this.l10n,
    required String languageCode,
    required this.categoryTitle,
    required this.accountName,
  }) : _french = languageCode == 'fr';

  final AppLocalizations l10n;
  final String Function(String categoryId) categoryTitle;
  final String Function(String accountId) accountName;
  final bool _french;

  String get separator => _french ? ';' : ',';

  static const _bom = '﻿';

  String build(Iterable<Transaction> transactions) {
    final rows = <List<String>>[
      [
        l10n.date,
        l10n.time,
        l10n.filterType,
        l10n.category,
        l10n.account,
        l10n.amount,
        l10n.currency,
        l10n.originalAmount,
        l10n.originalCurrency,
        l10n.note,
        l10n.recurringBadge,
      ],
      for (final t in transactions)
        [
          // ISO dates sort correctly and every spreadsheet understands them.
          DateFormat('yyyy-MM-dd').format(t.date),
          DateFormat('HH:mm').format(t.date),
          t.type == TransactionType.income ? l10n.typeIncome : l10n.typeExpense,
          _text(categoryTitle(t.categoryId)),
          _text(accountName(t.accountId)),
          // Signed, so a SUM() of the column gives the net result.
          _number(
            t.type == TransactionType.income
                ? t.amountInAccountCurr
                : -t.amountInAccountCurr,
          ),
          t.accountCurrency.code,
          t.amountInTransactionCurr == null
              ? ''
              : _number(t.amountInTransactionCurr!),
          t.transactionCurrency?.code ?? '',
          _text(t.comment ?? ''),
          t.recurringId == null ? '' : l10n.yes,
        ],
    ];
    return _bom +
        rows.map((row) => row.map(_quote).join(separator)).join('\r\n');
  }

  /// No thousands separator: spreadsheets would read "1 234,50" as text.
  String _number(double value) {
    final text = value.toStringAsFixed(2);
    return _french ? text.replaceAll('.', ',') : text;
  }

  /// A cell starting with = + - @ is run as a formula by Excel ("CSV
  /// injection"): prefixing an apostrophe keeps a note like "=1+1" as text.
  String _text(String value) =>
      value.isNotEmpty && '=+-@\t\r'.contains(value[0]) ? "'$value" : value;

  String _quote(String cell) {
    final needsQuotes =
        cell.contains(separator) ||
        cell.contains('"') ||
        cell.contains('\n') ||
        cell.contains('\r');
    return needsQuotes ? '"${cell.replaceAll('"', '""')}"' : cell;
  }
}
