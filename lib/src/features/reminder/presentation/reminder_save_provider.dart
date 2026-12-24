import 'package:clock/clock.dart';
import 'dart:async';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/reminder/data/reminder_repository.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/presentation/reminder_form_data.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_save_provider.g.dart';

/// Saves reminders and keeps their notifications in step.
@Riverpod(name: 'reminderSaveProvider')
class ReminderSaveController extends _$ReminderSaveController {
  @override
  FutureOr<void> build() {}

  ReminderRepository get _repository => ref.read(reminderRepositoryProvider);
  NotificationService get _notifications =>
      ref.read(notificationServiceProvider);

  Future<void> addOrEditReminder(ReminderFormData formData) async {
    if (!formData.isValid) {
      state = AsyncError(formData.validationError!, StackTrace.current);
      return;
    }
    final repository = _repository;
    final notifications = _notifications;
    final reminder = formData.toReminder(
      formData.id ?? ref.read(idGeneratorProvider)(),
    );
    final analytics = ref.read(analyticsServiceProvider);

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await repository.addOrEditReminder(reminder);
      // Also cancels the old schedule when an edit turns the reminder off.
      await _handleNotification(notifications, reminder);
    });
    if (ref.mounted) state = result;
    if (!result.hasError && formData.id == null) {
      analytics.track(AnalyticsEvent.reminderCreated);
    }
  }

  Future<void> deleteReminder(Reminder reminder) async {
    final notifications = _notifications;
    await _repository.deleteReminder(reminder);
    await notifications.cancelReminder(reminder.id);
  }

  Future<void> toggleReminder(Reminder reminder) async {
    final notifications = _notifications;
    final updated = reminder.copyWith(isActive: !reminder.isActive);
    await _repository.toggleReminder(updated);
    await _handleNotification(notifications, updated);
  }

  Future<void> checkAndDeactivateOnceReminders(List<Reminder> reminders) async {
    final repository = _repository;
    final now = clock.now();

    for (final reminder in reminders) {
      if (!reminder.isActive) continue;
      if (reminder.option != FrequencyOptions.once) continue;

      final scheduledDateTime = DateTime(
        reminder.date.year,
        reminder.date.month,
        reminder.date.day,
        reminder.time.hour,
        reminder.time.minute,
      );

      if (scheduledDateTime.isBefore(now)) {
        await repository.toggleReminder(reminder.copyWith(isActive: false));
      }
    }
  }

  void reset() => state = const AsyncData(null);

  static Future<void> _handleNotification(
    NotificationService notifications,
    Reminder reminder,
  ) async {
    if (reminder.isActive) {
      await notifications.scheduleReminder(reminder);
    } else {
      await notifications.cancelReminder(reminder.id);
    }
  }
}
