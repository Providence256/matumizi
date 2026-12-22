import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';

extension ReminderOrder on Reminder {
  /// When it next goes off after [now]: its date for a one-off (possibly
  /// past), else the next day, weekday or day of the month at its time.
  DateTime nextDue(DateTime now) {
    DateTime at(DateTime day) =>
        DateTime(day.year, day.month, day.day, time.hour, time.minute);
    final first = at(date);
    if (option == FrequencyOptions.once || !first.isBefore(now)) return first;

    switch (option) {
      case FrequencyOptions.daily:
        final today = at(now);
        return today.isBefore(now)
            ? at(now.add(const Duration(days: 1)))
            : today;
      case FrequencyOptions.weekly:
        final ahead = (date.weekday - now.weekday) % 7;
        final day = at(DateTime(now.year, now.month, now.day + ahead));
        return day.isBefore(now)
            ? at(DateTime(now.year, now.month, now.day + 7))
            : day;
      case FrequencyOptions.monthly:
        // Day 31 in a 30-day month: DateTime rolls over, like the OS does.
        final day = at(DateTime(now.year, now.month, date.day));
        return day.isBefore(now)
            ? at(DateTime(now.year, now.month + 1, date.day))
            : day;
      case FrequencyOptions.once:
        return first;
    }
  }
}

/// Active reminders first, soonest first; then the finished ones, the
/// latest first.
List<Reminder> sortReminders(Iterable<Reminder> reminders, DateTime now) {
  final active = reminders.where((r) => r.isActive).toList()
    ..sort((a, b) => a.nextDue(now).compareTo(b.nextDue(now)));
  final done = reminders.where((r) => !r.isActive).toList()
    ..sort((a, b) => b.nextDue(now).compareTo(a.nextDue(now)));
  return [...active, ...done];
}
