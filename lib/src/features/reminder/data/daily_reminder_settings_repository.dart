import 'package:matumizi/src/features/reminder/domain/daily_reminder_settings.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// The daily reminder's settings, stored as text in the `preferences` box.
class DailyReminderSettingsRepository {
  DailyReminderSettingsRepository(this._box);

  static const enabledKey = 'dailyReminderEnabled';
  static const timeKey = 'dailyReminderTime';

  final Box<String> _box;

  DailyReminderSettings load() => DailyReminderSettings(
    enabled: _box.get(enabledKey) != 'false',
    time: _parseTime(_box.get(timeKey)) ?? const TimeOfDay(hour: 20, minute: 0),
  );

  Future<void> saveEnabled(bool enabled) => _box.put(enabledKey, '$enabled');

  Future<void> saveTime(TimeOfDay time) =>
      _box.put(timeKey, '${time.hour}:${time.minute}');

  static TimeOfDay? _parseTime(String? value) {
    final parts = value?.split(':');
    if (parts == null || parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }
}

final dailyReminderSettingsRepositoryProvider =
    Provider<DailyReminderSettingsRepository>(
      (ref) => DailyReminderSettingsRepository(
        Hive.box<String>(HiveDataStore.preferencesBoxName),
      ),
    );
