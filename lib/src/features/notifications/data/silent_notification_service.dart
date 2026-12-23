import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';

/// [NotificationService] that never asks for the permission and schedules
/// nothing: for the demo mode (no permission dialog over the captures, no
/// demo reminder ringing on the phone later).
///
/// Every scheduling path asks [requestPermission] first and stops on false;
/// the user's own reminders, which don't, are no-ops here too.
class SilentNotificationService extends NotificationService {
  SilentNotificationService(super.plugin);

  @override
  Future<bool> requestPermission() async => false;

  /// No "notifications are off" banner over the captures.
  @override
  Future<bool> areEnabled() async => true;

  @override
  Future<void> scheduleReminder(Reminder reminder) async {}

  @override
  Future<void> rescheduleAll(Iterable<Reminder> reminders) async {}
}
