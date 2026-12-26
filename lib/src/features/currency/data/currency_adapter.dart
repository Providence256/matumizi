// How Currency is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

class CurrencyAdapter extends TypeAdapter<Currency> {
  @override
  final int typeId = 3;

  @override
  Currency read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Currency(
      code: fields[0] as String,
      name: fields[1] as String,
      symbol: fields[2] as String?,
      flag: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Currency obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.code)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.symbol)
      ..writeByte(3)
      ..write(obj.flag);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrencyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
