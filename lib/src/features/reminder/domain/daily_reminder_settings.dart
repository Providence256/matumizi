import 'package:flutter/material.dart';

/// The built-in "don't forget your expenses" reminder: on by default, at
/// 20:00.
class DailyReminderSettings {
  const DailyReminderSettings({
    this.enabled = true,
    this.time = const TimeOfDay(hour: 20, minute: 0),
  });

  final bool enabled;
  final TimeOfDay time;
}
