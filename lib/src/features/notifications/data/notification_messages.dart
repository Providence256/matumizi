part of 'notification_service.dart';

/// The app's own notifications: budget alerts, the weekly recap, the daily
/// tracking reminder and the subscription and debt reminders.
extension NotificationMessages on NotificationService {
  /// Shows a budget alert right away. One notification per budget: a newer
  /// alert (e.g. "exceeded" after "almost used") replaces the previous one.
  Future<void> showBudgetAlert(BudgetAlert alert) async {
    if (!await requestPermission()) return;

    final texts = l10n();
    await plugin.show(
      id: NotificationUtils.notificationId('budget:${alert.budget.id}'),
      title: alert.title(texts),
      body: alert.body(texts),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_alerts',
          texts.channelBudgetAlerts,
          channelDescription: texts.channelBudgetAlertsDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        // Also shown while the app is open (the user just saved an expense).
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
        ),
      ),
    );
  }

  Future<void> scheduleWeeklySummary(
    int id,
    DateTime at,
    WeeklySummary summary,
  ) async {
    if (!await requestPermission()) return;

    await plugin.zonedSchedule(
      id: id,
      title: summary.title,
      body: summary.body,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_summary',
          l10n().channelWeeklyRecap,
          channelDescription: l10n().channelWeeklyRecapDescription,
          // Multi-line body: one line per budget.
          styleInformation: BigTextStyleInformation(summary.body),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: NotificationService._scheduleMode,
      payload: NotificationService.weeklySummaryPayload,
    );
  }

  /// "Don't forget your expenses", on a day with nothing recorded yet.
  Future<void> scheduleDailyTrackingReminder(
    int id,
    DateTime at,
    AppLocalizations texts,
  ) async {
    if (!await requestPermission()) return;

    await plugin.zonedSchedule(
      id: id,
      title: texts.dailyReminderTitle,
      body: texts.dailyReminderBody,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_tracking',
          texts.channelDailyReminder,
          channelDescription: texts.channelDailyReminderDescription,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: NotificationService._scheduleMode,
      payload: NotificationService.dailyTrackingPayload,
    );
  }

  /// Replaces every pending subscription / debt reminder by [reminders].
  Future<void> schedulePaymentReminders(
    List<PaymentReminder> reminders,
    AppLocalizations texts,
  ) async {
    for (final pending in await plugin.pendingNotificationRequests()) {
      if (pending.payload == NotificationService.subscriptionReminderPayload ||
          pending.payload == NotificationService.debtReminderPayload) {
        await plugin.cancel(id: pending.id);
      }
    }
    if (reminders.isEmpty || !await requestPermission()) return;

    for (final reminder in reminders) {
      await plugin.zonedSchedule(
        id: NotificationUtils.notificationId(reminder.key),
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'payment_reminders',
            texts.channelPaymentReminders,
            channelDescription: texts.channelPaymentRemindersDescription,
            // A payment due: let through by Do Not Disturb when the user
            // allows reminders. (Not the daily tracking nudge.)
            category: AndroidNotificationCategory.reminder,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: NotificationService._scheduleMode,
        payload: reminder.kind == PaymentReminderKind.subscription
            ? NotificationService.subscriptionReminderPayload
            : NotificationService.debtReminderPayload,
      );
    }
  }
}
