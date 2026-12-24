import 'package:clock/clock.dart';

/// Dates picked on a calendar come at midnight: they carry no time.
extension DayTime on DateTime {
  /// This day at the time of day of [time] (to the minute).
  DateTime atTimeOf(DateTime time) =>
      DateTime(year, month, day, time.hour, time.minute);

  /// False for a bare day (midnight): its time is unknown, not 00:00.
  bool get hasTimeOfDay => hour != 0 || minute != 0;
}

/// The day chosen on a calendar, with a time: the one it had (editing
/// keeps it), else the current time, as the moment it was entered.
DateTime pickedDay(DateTime day, {DateTime? previous, DateTime? now}) =>
    day.atTimeOf(
      previous != null && previous.hasTimeOfDay
          ? previous
          : (now ?? clock.now()),
    );
