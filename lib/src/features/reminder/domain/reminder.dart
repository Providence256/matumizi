// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';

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

  final String id;
  final String name;
  final FrequencyOptions option;
  final DateTime date;
  final TimeOfDay time;
  final String comment;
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
