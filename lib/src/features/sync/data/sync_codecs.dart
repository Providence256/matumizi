import 'dart:convert';
import 'package:matumizi/src/features/currency/domain/currency.dart';

typedef Json = Map<String, Object?>;

/// How one model goes to and from the cloud.
///
/// Methods, not public function fields: codecs are used through
/// `SyncCodec<dynamic>` (a list of collections of different types), and
/// reading a `(Account) => String` field through that type fails at
/// runtime, while calling a method is checked correctly.
class SyncCodec<T> {
  const SyncCodec({
    required String Function(T) idOf,
    required Json Function(T) encode,
    required T Function(Json) decode,
    T Function(T remote, T local)? keepLocal,
  }) : _idOf = idOf,
       _encode = encode,
       _decode = decode,
       _keepLocal = keepLocal;

  final String Function(T) _idOf;
  final Json Function(T) _encode;
  final T Function(Json) _decode;
  final T Function(T remote, T local)? _keepLocal;

  String idOf(T value) => _idOf(value);

  Json encode(T value) => _encode(value);

  T decode(Json json) => _decode(json);

  /// [remote] with what isn't synced put back from [local] (a computed
  /// balance, attachments that only exist on this device).
  T keepLocal(T remote, T local) =>
      _keepLocal == null ? remote : _keepLocal(remote, local);
}

/// Same content gives the same text, whatever the key order or number type
/// Firestore hands back: used to tell real changes from echoes.
String canonicalJson(Object? value) => jsonEncode(_canonical(value));

Object? _canonical(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => '$k').toList()..sort();
    return {for (final k in keys) k: _canonical(value[k])};
  }
  if (value is List) return value.map(_canonical).toList();
  if (value is double && value == value.roundToDouble()) return value.toInt();
  return value;
}

double jsonDouble(Object? value) => (value as num).toDouble();
double? jsonDoubleOrNull(Object? value) => (value as num?)?.toDouble();
DateTime jsonDate(Object? value) =>
    DateTime.fromMillisecondsSinceEpoch((value as num).toInt());

Json currencyJson(Currency c) => {
  'code': c.code,
  'name': c.name,
  'symbol': c.symbol,
  'flag': c.flag,
};

Currency currencyFromJson(Object? value) {
  final json = value as Map;
  return Currency(
    code: json['code'] as String,
    name: json['name'] as String,
    symbol: json['symbol'] as String?,
    flag: json['flag'] as String?,
  );
}

Currency? currencyFromJsonOrNull(Object? value) =>
    value == null ? null : currencyFromJson(value);

/// The default currency, as stored in the user's settings document.
Json encodeCurrency(Currency c) => currencyJson(c);
Currency decodeCurrency(Object? json) => currencyFromJson(json);
