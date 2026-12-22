// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_rates.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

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
