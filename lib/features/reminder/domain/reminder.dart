// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';

import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';
part 'reminder.g.dart';

@HiveType(typeId: 6)
class Reminder {
  Reminder({
    required this.id,
    required this.name,
    required this.option,
    required this.date,
    required this.time,
    required this.comment,
    this.isActive = false,
  });

  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final FrequencyOptions option;
  @HiveField(3)
  final DateTime date;
  @HiveField(4)
  final TimeOfDay time;
  @HiveField(5)
  final String comment;
  @HiveField(6)
  final bool isActive;

  Reminder copyWith({
    String? id,
    String? name,
    FrequencyOptions? option,
    DateTime? date,
    TimeOfDay? time,
    String? comment,
    bool? isActive,
  }) {
    return Reminder(
      id: id ?? this.id,
      name: name ?? this.name,
      option: option ?? this.option,
      date: date ?? this.date,
      time: time ?? this.time,
      comment: comment ?? this.comment,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(covariant Reminder other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.option == option &&
        other.date == date &&
        other.time == time &&
        other.comment == comment &&
        other.isActive == isActive;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        option.hashCode ^
        date.hashCode ^
        time.hashCode ^
        comment.hashCode ^
        isActive.hashCode;
  }
}
