// How Account is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

/// Hand-written (not generated) to add the opening balance (field 7) while
/// still reading accounts saved before it existed.
class AccountAdapter extends TypeAdapter<Account> {
  @override
  final int typeId = 2;

  @override
  Account read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    final balance = fields[3] as double;
    return Account(
      id: fields[0] as String,
      name: fields[1] as String,
      currency: fields[2] as Currency,
      balance: balance,
      // Older records: computed once by HiveDataStore's migration.
      openingBalance: fields[7] as double? ?? balance,
      iconName: fields[4] as String,
      iconColor: fields[5] as Color,
      isDefault: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Account obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.currency)
      ..writeByte(3)
      ..write(obj.balance)
      ..writeByte(4)
      ..write(obj.iconName)
      ..writeByte(5)
      ..write(obj.iconColor)
      ..writeByte(6)
      ..write(obj.isDefault)
      ..writeByte(7)
      ..write(obj.openingBalance);
  }
}
