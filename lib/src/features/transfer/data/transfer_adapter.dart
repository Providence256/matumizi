// How Transfer is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

/// Hand-written (not generated) so it can still read the old format, where
/// both Accounts were embedded (fields 1 and 2). New records store ids
/// (fields 7, 8) and currencies (fields 9, 10).
class TransferAdapter extends TypeAdapter<Transfer> {
  @override
  final int typeId = 7;

  @override
  Transfer read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    final legacyFrom = fields[1] as Account?;
    final legacyTo = fields[2] as Account?;

    return Transfer(
      id: fields[0] as String,
      fromAccountId: fields[7] as String? ?? legacyFrom!.id,
      toAccountId: fields[8] as String? ?? legacyTo!.id,
      fromCurrency: fields[9] as Currency? ?? legacyFrom!.currency,
      toCurrency: fields[10] as Currency? ?? legacyTo!.currency,
      amountFrom: fields[3] as double,
      amountTo: fields[4] as double,
      date: fields[5] as DateTime,
      comment: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Transfer obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(3)
      ..write(obj.amountFrom)
      ..writeByte(4)
      ..write(obj.amountTo)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.comment)
      ..writeByte(7)
      ..write(obj.fromAccountId)
      ..writeByte(8)
      ..write(obj.toAccountId)
      ..writeByte(9)
      ..write(obj.fromCurrency)
      ..writeByte(10)
      ..write(obj.toCurrency);
  }
}
