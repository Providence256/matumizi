import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/domain/reminder_form_data.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

class ReminderFormController extends StateNotifier<ReminderFormData> {
  // New reminders start active: otherwise saving one schedules nothing
  // until the user also flips its switch.
  ReminderFormController()
    : super(ReminderFormData(option: FrequencyOptions.once, isActive: true));

  ReminderFormController.fromState(super.initialState);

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
    state = ReminderFormData(option: FrequencyOptions.once, isActive: true);
  }
}

final reminderFormProvider = StateNotifierProvider.autoDispose
    .family<ReminderFormController, ReminderFormData, Reminder?>((
      ref,
      reminder,
    ) {
      if (reminder != null) {
        return ReminderFormController.fromState(
          ReminderFormData(
            id: reminder.id,
            name: reminder.name,
            option: reminder.option,
            date: reminder.date,
            time: reminder.time,
            comment: reminder.comment,
            isActive: reminder.isActive,
          ),
        );
      }
      return ReminderFormController();
    });
