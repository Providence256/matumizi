import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';

/// The full export file: everything the user has in the app, as JSON.
///
/// The records are written exactly as the cloud sync stores them
/// (`features/sync/data/*_codecs.dart`), so a restore can read them back with
/// the same code. Dates are milliseconds since 1970 (UTC), colours ARGB
/// integers, amounts numbers. Account balances are not stored: they are
/// rebuilt from the opening balance and the transactions. Receipt photos are
/// not in the file (only their names): they stay on the phone and in the
/// cloud.
///
/// ```json
/// {
///   "app": "Matumizi",
///   "format": 1,
///   "appVersion": "1.0.0",
///   "exportedAt": "2026-12-23T09:30:00.000Z",
///   "settings": {"defaultCurrency": {"code": "USD", ...}},
///   "data": {"accounts": [...], "transactions": [...], ...}
/// }
/// ```
abstract final class BackupFormat {
  static const app = 'Matumizi';

  /// Raised when the file changes in a way older restores can't read.
  static const version = 1;

  static Json build({
    required DateTime exportedAt,
    required String appVersion,
    required Json? defaultCurrency,
    required Map<String, List<Json>> data,
  }) => {
    'app': app,
    'format': version,
    'appVersion': appVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'settings': {'defaultCurrency': defaultCurrency},
    'data': data,
  };

  /// Indented: the file can be read (and checked) in any text editor.
  static String encode(Json backup) =>
      const JsonEncoder.withIndent('  ').convert(backup);

  /// Reads an export file. Throws [BackupFileException] if it is not one,
  /// or comes from a newer app version whose format this one can't read.
  static BackupContent read(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupFileException(BackupFileProblem.notAnExport);
    }
    if (json is! Map || json['app'] != app || json['data'] is! Map) {
      throw const BackupFileException(BackupFileProblem.notAnExport);
    }
    final format = json['format'];
    if (format is! int) {
      throw const BackupFileException(BackupFileProblem.notAnExport);
    }
    if (format > version) {
      throw const BackupFileException(BackupFileProblem.newerVersion);
    }
    final settings = json['settings'];
    final currency = settings is Map ? settings['defaultCurrency'] : null;
    return BackupContent(
      defaultCurrency: currency is Map
          ? Map<String, Object?>.from(currency)
          : null,
      data: {
        for (final MapEntry(:key, :value) in (json['data'] as Map).entries)
          if (value is List) '$key': value,
      },
    );
  }

  /// "matumizi_2026-12-23.json".
  static String fileName(DateTime day) =>
      'matumizi_${DateFormat('yyyy-MM-dd').format(day)}.json';
}

/// What an export file holds, before it is checked record by record.
class BackupContent {
  const BackupContent({required this.defaultCurrency, required this.data});

  final Json? defaultCurrency;

  /// Records by collection name ("accounts", "transactions"...).
  final Map<String, List<Object?>> data;
}

enum BackupFileProblem {
  /// Not JSON, or not a Matumizi export.
  notAnExport,

  /// Made by a newer version of the app: update the app first.
  newerVersion,
}

class BackupFileException implements Exception {
  const BackupFileException(this.problem);

  final BackupFileProblem problem;

  @override
  String toString() => 'BackupFileException(${problem.name})';
}
