import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/presentation/reminder_form_data.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_form_controller.g.dart';

/// The add / edit reminder form. Keyed by the reminder being edited, or
/// null for a new one.
@Riverpod(name: 'reminderFormProvider')
class ReminderFormController extends _$ReminderFormController {
  @override
  ReminderFormData build(Reminder? reminder) {
    if (reminder == null) return _empty();
    return ReminderFormData(
      id: reminder.id,
      name: reminder.name,
      option: reminder.option,
      date: reminder.date,
      time: reminder.time,
      comment: reminder.comment,
      isActive: reminder.isActive,
    );
  }

  // New reminders start active: otherwise saving one schedules nothing
  // until the user also flips its switch.
  static ReminderFormData _empty() =>
      ReminderFormData(option: FrequencyOptions.once, isActive: true);

  void updateName(String name) {
    state = state.copyWith(name: name);
  }

  void updateFrequencyOption(FrequencyOptions option) {
    state = state.copyWith(option: option);
  }

  void updateDate(DateTime date) {
    state = state.copyWith(date: date);
  }

  void updateTime(TimeOfDay time) {
    state = state.copyWith(time: time);
  }

  void updateComment(String comment) {
    state = state.copyWith(comment: comment);
  }

  void reset() {
    state = _empty();
  }
}
