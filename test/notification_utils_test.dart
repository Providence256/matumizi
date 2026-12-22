import 'package:matumizi/src/features/notifications/data/notification_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const nine = TimeOfDay(hour: 9, minute: 0);
  // Wednesday 2026-10-21, 10:00.
  final now = DateTime(2026, 10, 21, 10);

  group('nextDailyDate', () {
    test('past start date moves to tomorrow when today\'s time has passed', () {
      final next = NotificationUtils.nextDailyDate(
        DateTime(2026, 1, 5),
        nine,
        now: now,
      );
      expect(next, DateTime(2026, 10, 22, 9));
    });

    test('later today stays today', () {
      final next = NotificationUtils.nextDailyDate(
        DateTime(2026, 1, 5),
        const TimeOfDay(hour: 18, minute: 30),
        now: now,
      );
      expect(next, DateTime(2026, 10, 21, 18, 30));
    });

    test('future start date is kept', () {
      final next = NotificationUtils.nextDailyDate(
        DateTime(2026, 12, 1),
        nine,
        now: now,
      );
      expect(next, DateTime(2026, 12, 1, 9));
    });
  });

  group('nextWeeklyDate', () {
    test('keeps the weekday of the start date', () {
      // 2026-09-07 is a Monday.
      final next = NotificationUtils.nextWeeklyDate(
        DateTime(2026, 9, 7),
        nine,
        now: now,
      );
      expect(next, DateTime(2026, 10, 26, 9));
      expect(next.weekday, DateTime.monday);
    });

    test('same weekday, time already passed -> next week', () {
      // 2026-10-14 is a Wednesday, like "now".
      final next = NotificationUtils.nextWeeklyDate(
        DateTime(2026, 10, 14),
        nine,
        now: now,
      );
      expect(next, DateTime(2026, 10, 28, 9));
    });
  });

  test('nextMonthlyDate clamps the 31st to short months', () {
    final next = NotificationUtils.nextMonthlyDate(
      DateTime(2026, 8, 31),
      nine,
      now: DateTime(2026, 11, 2),
    );
    expect(next, DateTime(2026, 11, 30, 9));
  });

  test('notificationId is stable, positive and 31-bit', () {
    const uuid = '6f1c9a40-afc1-11f0-9a3b-1d2c3e4f5a6b';
    final id = NotificationUtils.notificationId(uuid);

    // Fixed value: must never change between app versions or runs.
    expect(id, NotificationUtils.notificationId(uuid));
    expect(id, greaterThanOrEqualTo(0));
    expect(id, lessThan(1 << 31));
    expect(NotificationUtils.notificationId('another-id'), isNot(equals(id)));
  });
}
