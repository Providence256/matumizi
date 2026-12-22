import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';

class ReminderFormData {
  ReminderFormData({
    this.id,
    this.name,
    required this.option,
    this.date,
    this.time,
    this.comment,
    this.isActive = false,
  });

  final String? id;
  final String? name;
  final FrequencyOptions option;
  final DateTime? date;
  final TimeOfDay? time;
  final String? comment;
  final bool isActive;

  ReminderFormData copyWith({
    String? id,
    String? name,
    FrequencyOptions? option,
    DateTime? date,
    TimeOfDay? time,
    String? comment,
    bool? isActive,
  }) {
    return ReminderFormData(
      id: id ?? this.id,
      name: name ?? this.name,
      option: option ?? this.option,
      date: date ?? this.date,
      time: time ?? this.time,
      comment: comment ?? this.comment,
      isActive: isActive ?? this.isActive,
    );
  }

  Reminder toReminder(String id) {
    if (!isValid) {
      throw StateError('Cannot create a reminder from invalid form data');
    }

    return Reminder(
      id: id,
      name: name!,
      option: option,
      date: date!,
      time: time!,
      isActive: isActive,
      // Optional: the reminder's name is enough for the notification.
      comment: comment?.trim() ?? '',
    );
  }

  bool get isValid => validationError == null;

  AppException? get validationError {
    if (name == null || name!.trim().isEmpty) {
      return AppException.reminderNameRequired;
    }
    if (date == null) return AppException.dateRequired;
    if (time == null) return AppException.timeRequired;

    return null;
  }
}
