// How ExchangeRates is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';

class ExchangeRatesAdapter extends TypeAdapter<ExchangeRates> {
  @override
  final int typeId = 5;

  @override
  ExchangeRates read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExchangeRates(
      base: fields[0] as String,
      rates: (fields[1] as Map).cast<String, double>(),
      nextUpdateUnix: fields[2] as int,
      lastUpdateUnix: fields[3] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, ExchangeRates obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.base)
      ..writeByte(1)
      ..write(obj.rates)
      ..writeByte(2)
      ..write(obj.nextUpdateUnix)
      ..writeByte(3)
      ..write(obj.lastUpdateUnix);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExchangeRatesAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
