import 'package:flutter/material.dart';

import 'package:matumizi/src/features/currency/domain/currency.dart';

class Account {
  Account({
    required this.id,
    required this.name,
    required this.currency,
    this.balance = 0.0,
    double? openingBalance,
    required this.iconName,
    required this.iconColor,
    this.isDefault = false,
  }) : openingBalance = openingBalance ?? balance;

  final String id;
  final String name;
  final Currency currency;

  /// Current balance. Kept up to date as transactions and transfers are
  /// saved, and recomputed from [openingBalance] after a sync (see
  /// BalanceCalculator), so it can't drift between devices.
  final double balance;

  /// Balance the account was created with (or set to by the user). With the
  /// transactions and transfers, it is enough to rebuild [balance].
  final double openingBalance;
  final String iconName;
  final Color iconColor;
  final bool isDefault;

  @override
  String toString() {
    return 'Account(id: $id, name: $name, currency: $currency, balance: $balance, openingBalance: $openingBalance, iconName: $iconName, iconColor: $iconColor, isDefault: $isDefault)';
  }

  @override
  bool operator ==(covariant Account other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.currency == currency &&
        other.balance == balance &&
        other.openingBalance == openingBalance &&
        other.iconName == iconName &&
        other.iconColor == iconColor &&
        other.isDefault == isDefault;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    currency,
    balance,
    openingBalance,
    iconName,
    iconColor,
    isDefault,
  );

  Account copyWith({
    String? id,
    String? name,
    Currency? currency,
    double? balance,
    double? openingBalance,
    String? iconName,
    Color? iconColor,
    bool? isDefault,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      balance: balance ?? this.balance,
      openingBalance: openingBalance ?? this.openingBalance,
      iconName: iconName ?? this.iconName,
      iconColor: iconColor ?? this.iconColor,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
