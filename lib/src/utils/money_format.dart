import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:intl/intl.dart';

/// Amounts in the app's language: "$ 1,234.50" in English,
/// "1 234,50 $" in French. Follows [Intl.defaultLocale], which the app sets
/// from the chosen language.
class MoneyFormat {
  static final _full = <String, NumberFormat>{};
  static final _compact = <String, NumberFormat>{};

  static String get _locale => Intl.defaultLocale ?? 'en';

  /// French (and most of Europe) writes the currency after the number.
  static bool get _symbolAfter => _locale.startsWith('fr');

  static String format(double amount, Currency currency) {
    final number = _full
        .putIfAbsent(_locale, () => NumberFormat('#,##0.00', _locale))
        .format(amount);
    return _symbolAfter
        ? '$number ${_label(currency)}'
        : '${_label(currency)} $number';
  }

  /// "$1.2K": for chart axes, where space is tight.
  static String compact(double amount, Currency currency) {
    final number = _compact
        .putIfAbsent(_locale, () => NumberFormat.compact(locale: _locale))
        .format(amount);
    return _symbolAfter
        ? '$number ${_label(currency)}'
        : '${_label(currency)}$number';
  }

  static String _label(Currency currency) => currency.symbol ?? currency.code;
}

/// "+12%" in English, "+12 %" in French; [signed] adds "+" to increases.
String formatPercent(double value, {bool signed = false}) {
  final rounded = value.round();
  final sign = signed && rounded > 0 ? '+' : '';
  final space = (Intl.defaultLocale ?? 'en').startsWith('fr') ? ' ' : '';
  return '$sign$rounded$space%';
}
