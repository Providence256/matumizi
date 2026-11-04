import 'package:expense_tracker/core/domain/app_error.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';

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
      comment: comment!,
    );
  }

  bool get isValid => validationError == null;

  AppError? get validationError {
    if (name == null || name!.trim().isEmpty) {
      return AppError.reminderNameRequired;
    }
    if (date == null) return AppError.dateRequired;
    if (time == null) return AppError.timeRequired;
    if (comment == null) return AppError.commentRequired;

    return null;
  }
}
