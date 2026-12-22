import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/domain/reminder_order.dart';

Reminder reminder(
  String id,
  FrequencyOptions option,
  DateTime date, {
  TimeOfDay time = const TimeOfDay(hour: 9, minute: 0),
  bool active = true,
}) => Reminder(
  id: id,
  name: id,
  option: option,
  date: date,
  time: time,
  comment: '',
  isActive: active,
);

void main() {
  // Thursday 17 December 2026, 12:00.
  final now = DateTime(2026, 12, 17, 12);

  test('a one-off goes off on its date', () {
    final r = reminder('r', FrequencyOptions.once, DateTime(2026, 12, 20));
    expect(r.nextDue(now), DateTime(2026, 12, 20, 9));
  });

  test('daily: today if the time is still ahead, else tomorrow', () {
    final start = DateTime(2026, 11, 1);
    expect(
      reminder('r', FrequencyOptions.daily, start).nextDue(now),
      DateTime(2026, 12, 18, 9),
    );
    expect(
      reminder(
        'r',
        FrequencyOptions.daily,
        start,
        time: const TimeOfDay(hour: 20, minute: 0),
      ).nextDue(now),
      DateTime(2026, 12, 17, 20),
    );
  });

  test('weekly: the next same weekday', () {
    // Started on a Monday.
    final r = reminder('r', FrequencyOptions.weekly, DateTime(2026, 11, 2));
    expect(r.nextDue(now), DateTime(2026, 12, 21, 9));
    // Started on a Thursday, time already past today: next week.
    final t = reminder('t', FrequencyOptions.weekly, DateTime(2026, 11, 5));
    expect(t.nextDue(now), DateTime(2026, 12, 24, 9));
  });

  test('monthly: the same day this month, or next month', () {
    expect(
      reminder(
        'r',
        FrequencyOptions.monthly,
        DateTime(2026, 1, 25),
      ).nextDue(now),
      DateTime(2026, 12, 25, 9),
    );
    expect(
      reminder(
        'r',
        FrequencyOptions.monthly,
        DateTime(2026, 1, 5),
      ).nextDue(now),
      DateTime(2027, 1, 5, 9),
    );
  });

  test('a future start date is the next one, whatever the frequency', () {
    final r = reminder('r', FrequencyOptions.weekly, DateTime(2027, 2, 1));
    expect(r.nextDue(now), DateTime(2027, 2, 1, 9));
  });

  test('active soonest first, then the finished ones', () {
    final sorted = sortReminders([
      reminder('water', FrequencyOptions.once, DateTime(2026, 12, 20)),
      reminder(
        'old',
        FrequencyOptions.once,
        DateTime(2026, 12, 1),
        active: false,
      ),
      reminder('rent', FrequencyOptions.once, DateTime(2026, 12, 19)),
      reminder('daily', FrequencyOptions.daily, DateTime(2026, 1, 1)),
    ], now);

    expect(sorted.map((r) => r.id), ['daily', 'rent', 'water', 'old']);
  });
}
