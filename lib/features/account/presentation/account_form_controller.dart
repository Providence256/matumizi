import 'package:expense_tracker/features/account/domain/account_state.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

class AccountFormController extends StateNotifier<AccountState> {
  AccountFormController(Currency? defaultCurrency)
    : super(AccountState(currency: defaultCurrency));

  AccountFormController.fromState(super.initialState);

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

final accountFormProvider = StateNotifierProvider.autoDispose
    .family<AccountFormController, AccountState, Account?>((ref, account) {
      if (account != null) {
        return AccountFormController.fromState(
          AccountState(
            id: account.id,
            name: account.name,
            currency: account.currency,
            balance: account.balance,
            iconName: account.iconName,
            iconColor: account.iconColor,
            isDefault: account.isDefault,
          ),
        );
      }

      final defaultCurrency = ref.read(defaultCurrencyProvider);
      return AccountFormController(defaultCurrency);
    });
