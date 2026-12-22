import 'package:matumizi/src/features/reminder/data/daily_reminder_settings_repository.dart';
import 'package:matumizi/src/features/reminder/domain/daily_reminder_settings.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'daily_reminder_settings_controller.g.dart';

/// The daily reminder's settings in use, read by its card and its
/// scheduler.
@Riverpod(keepAlive: true, name: 'dailyReminderSettingsProvider')
class DailyReminderSettingsController
    extends _$DailyReminderSettingsController {
  @override
  DailyReminderSettings build() =>
      ref.watch(dailyReminderSettingsRepositoryProvider).load();

  DailyReminderSettingsRepository get _repository =>
      ref.read(dailyReminderSettingsRepositoryProvider);

  Future<void> setEnabled(bool enabled) async {
    state = DailyReminderSettings(enabled: enabled, time: state.time);
    await _repository.saveEnabled(enabled);
  }

  Future<void> setTime(TimeOfDay time) async {
    state = DailyReminderSettings(enabled: state.enabled, time: time);
    await _repository.saveTime(time);
  }
}
