import 'package:expense_tracker/models/currency.dart';
import 'package:flutter/cupertino.dart';

enum CurrencyScreenMode {
  defaultCurrency,
  transaction,
  account,
  budget,
  goal,
  debt,
}

class CurrencyScreenArgs {
  CurrencyScreenArgs({
    this.mode = CurrencyScreenMode.defaultCurrency,
    this.selectedCurrency,
    this.onSelect,
  });

  final CurrencyScreenMode mode;
  final Currency? selectedCurrency;
  final ValueChanged<Currency>? onSelect;
}
