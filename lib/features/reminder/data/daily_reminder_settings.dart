import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';

class DailyReminderSettings {
  const DailyReminderSettings({
    this.enabled = true,
    this.time = const TimeOfDay(hour: 20, minute: 0),
  });

  final bool enabled;
  final TimeOfDay time;
}

/// The built-in "don't forget your expenses" reminder: on by default, at
/// 20:00. Stored as text in the `preferences` box.
class DailyReminderSettingsController
    extends StateNotifier<DailyReminderSettings> {
  DailyReminderSettingsController(this._box)
    : super(
        DailyReminderSettings(
          enabled: _box.get(enabledKey) != 'false',
          time:
              _parseTime(_box.get(timeKey)) ??
              const TimeOfDay(hour: 20, minute: 0),
        ),
      );

  static const enabledKey = 'dailyReminderEnabled';
  static const timeKey = 'dailyReminderTime';

  final Box<String> _box;

  static TimeOfDay? _parseTime(String? value) {
    final parts = value?.split(':');
    if (parts == null || parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> setEnabled(bool enabled) async {
    state = DailyReminderSettings(enabled: enabled, time: state.time);
    await _box.put(enabledKey, '$enabled');
  }

  Future<void> setTime(TimeOfDay time) async {
    state = DailyReminderSettings(enabled: state.enabled, time: time);
    await _box.put(timeKey, '${time.hour}:${time.minute}');
  }
}

final dailyReminderSettingsProvider =
    StateNotifierProvider<
      DailyReminderSettingsController,
      DailyReminderSettings
    >(
      (ref) => DailyReminderSettingsController(
        Hive.box<String>(HiveDataStore.preferencesBoxName),
      ),
    );
