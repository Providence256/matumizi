import 'package:clock/clock.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationUtils {
  static tz.TZDateTime toTZDateTime(DateTime date, TimeOfDay time) {
    final local = tz.local;

    return tz.TZDateTime(
      local,
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  /// First occurrence at [time], on [from] or later, that is not in the past.
  /// A repeating notification scheduled in the past fires immediately on
  /// Android, so daily/weekly reminders must start from a future date.
  static DateTime nextDailyDate(
    DateTime from,
    TimeOfDay time, {
    DateTime? now,
  }) => _nextAfter(from, time, stepDays: 1, now: now ?? clock.now());

  /// Like [nextDailyDate], keeping the weekday of [from].
  static DateTime nextWeeklyDate(
    DateTime from,
    TimeOfDay time, {
    DateTime? now,
  }) => _nextAfter(from, time, stepDays: 7, now: now ?? clock.now());

  static DateTime _nextAfter(
    DateTime from,
    TimeOfDay time, {
    required int stepDays,
    required DateTime now,
  }) {
    var candidate = DateTime(
      from.year,
      from.month,
      from.day,
      time.hour,
      time.minute,
    );

    if (candidate.isBefore(now)) {
      // Jump close to today in one step, then adjust.
      final daysBehind = now.difference(candidate).inDays;
      final steps = daysBehind ~/ stepDays;
      candidate = DateTime(
        candidate.year,
        candidate.month,
        candidate.day + steps * stepDays,
        time.hour,
        time.minute,
      );
    }

    while (candidate.isBefore(now)) {
      // Building from day numbers (not adding a Duration) keeps the time of
      // day correct across daylight-saving changes.
      candidate = DateTime(
        candidate.year,
        candidate.month,
        candidate.day + stepDays,
        time.hour,
        time.minute,
      );
    }

    return candidate;
  }

  /// Notification id derived from the reminder's uuid. Unlike
  /// [String.hashCode], FNV-1a gives the same value on every app run, so a
  /// reminder can still be cancelled after a restart. Kept within 31 bits
  /// because Android notification ids are 32-bit signed ints.
  static int notificationId(String id) {
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

  static DateTime nextMonthlyDate(
    DateTime from,
    TimeOfDay time, {
    DateTime? now,
  }) {
    now ??= clock.now();

    DateTime candidate = DateTime(
      from.year,
      from.month,
      from.day,
      time.hour,
      time.minute,
    );

    while (candidate.isBefore(now)) {
      final nextMonth = candidate.month + 1;
      final nextYear = candidate.year + (nextMonth > 12 ? 1 : 0);
      final clampedMonth = nextMonth > 12 ? 1 : nextMonth;

      final daysInMonth = DateUtils.getDaysInMonth(nextYear, clampedMonth);
      final clampedDay = from.day.clamp(1, daysInMonth);

      candidate = DateTime(
        nextYear,
        clampedMonth,
        clampedDay,
        time.hour,
        time.minute,
      );
    }

    return candidate;
  }

  static NotificationDetails notificationDetails(AppLocalizations l10n) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'reminder_channel',
        l10n.channelReminders,
        channelDescription: l10n.channelRemindersDescription,
        importance: Importance.high,
        priority: Priority.high,
        // Let through by Do Not Disturb when the user allows reminders.
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }
}
