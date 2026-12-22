// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

class AccountState {
  AccountState({
    this.id,
    this.name,
    this.currency,
    this.balance = 0.0,
    this.iconName,
    this.iconColor,
    this.isDefault = false,
  });

  final String? id;
  final String? name;
  final Currency? currency;
  final String? iconName;
  final Color? iconColor;
  final double balance;
  final bool isDefault;

  AccountState copyWith({
    String? id,
    String? name,
    Currency? currency,
    String? iconName,
    Color? iconColor,
    double? balance,
    bool? isDefault,
  }) {
    return AccountState(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      iconName: iconName ?? this.iconName,
      iconColor: iconColor ?? this.iconColor,
      balance: balance ?? this.balance,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Account toAccount(String id) {
    if (!isValid) {
      throw StateError('Cannot create account from invalid form data');
    }
    return Account(
      id: id,
      name: name!,
      currency: currency!,
      iconName: iconName!,
      iconColor: iconColor!,
      balance: balance,
      isDefault: isDefault,
    );
  }

  bool get isValid => validationError == null;

  AppException? get validationError {
    if (balance < 0) {
      return AppException.balanceNegative;
    }

    if (balance > 100000000) {
      return AppException.amountMax;
    }

    if (name == null || name!.trim().isEmpty) return AppException.nameRequired;
    if (iconName == null) return AppException.iconRequired;
    if (iconColor == null) return AppException.colorRequired;

    return null;
  }
}
