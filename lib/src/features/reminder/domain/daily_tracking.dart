import 'package:flutter/material.dart';

/// When the "you forgot your expenses" reminder should fire: the next [days]
/// days at [time], starting today if [time] is still ahead, skipping every
/// day that already has a transaction dated on it.
List<DateTime> dailyTrackingDates({
  required DateTime now,
  required TimeOfDay time,
  required Iterable<DateTime> transactionDates,
  int days = 14,
}) {
  final trackedDays = {
    for (final date in transactionDates)
      DateTime(date.year, date.month, date.day),
  };

  var first = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  if (!first.isAfter(now)) {
    first = DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
  }

  return [
        for (var i = 0; i < days; i++)
          DateTime(
            first.year,
            first.month,
            first.day + i,
            time.hour,
            time.minute,
          ),
      ]
      .where((d) => !trackedDays.contains(DateTime(d.year, d.month, d.day)))
      .toList();
}
