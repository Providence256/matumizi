// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:hive/hive.dart';
part 'currency.g.dart';

@HiveType(typeId: 3)
class Currency {
  Currency({required this.code, required this.name, this.symbol, this.flag});

  @HiveField(0)
  final String code;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String? symbol;
  @HiveField(3)
  final String? flag;

  Currency copyWith({
    String? code,
    String? name,
    String? symbol,
    String? flag,
  }) {
    return Currency(
      code: code ?? this.code,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      flag: flag ?? this.flag,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'code': code,
      'name': name,
      'symbol': symbol,
      'flag': flag,
    };
  }

  factory Currency.fromMap(Map<String, dynamic> map) {
    return Currency(
      code: map['code'] as String,
      name: map['name'] as String,
      symbol: map['symbol'] as String?,
      flag: map['flag'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory Currency.fromJson(String source) =>
      Currency.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Currency(code: $code, name: $name, symbol: $symbol, flag: $flag)';
  }

  @override
  bool operator ==(covariant Currency other) {
    if (identical(this, other)) return true;

    return other.code == code &&
        other.name == name &&
        other.symbol == symbol &&
        other.flag == flag;
  }

  @override
  int get hashCode {
    return code.hashCode ^ name.hashCode ^ symbol.hashCode ^ flag.hashCode;
  }
}
