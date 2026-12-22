import 'package:matumizi/src/features/account/domain/account_state.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'account_form_controller.g.dart';

/// The add / edit account form. Keyed by the account being edited, or null
/// for a new one (which starts in the default currency).
@Riverpod(name: 'accountFormProvider')
class AccountFormController extends _$AccountFormController {
  @override
  AccountState build(Account? account) {
    if (account == null) {
      return AccountState(currency: ref.read(defaultCurrencyProvider));
    }
    return AccountState(
      id: account.id,
      name: account.name,
      currency: account.currency,
      balance: account.balance,
      iconName: account.iconName,
      iconColor: account.iconColor,
      isDefault: account.isDefault,
    );
  }

  void updateAmount(double? balance) {
    state = state.copyWith(balance: balance);
  }

  void getAccountId(String accountId) {
    state = state.copyWith(id: accountId);
  }

  void updateAccountName(String name) {
    state = state.copyWith(name: name);
  }

  void updateIcon(String iconName) {
    state = state.copyWith(iconName: iconName);
  }

  void updateColor(Color? color) {
    state = state.copyWith(iconColor: color);
  }

  void updateCurrency(Currency? currency) {
    state = state.copyWith(currency: currency);
  }

  void reset() {
    state = AccountState();
  }
}
