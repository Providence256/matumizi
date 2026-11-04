import 'package:expense_tracker/features/subscriptions/domain/payment_reminders.dart';
import 'dart:io';

import 'package:expense_tracker/core/utils/notification_utils.dart';
import 'package:expense_tracker/features/budget/domain/budget_alerts.dart';
import 'package:expense_tracker/features/budget/domain/weekly_summary.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/timezone.dart';

class NotificationService {
  NotificationService(this.plugin);

  final FlutterLocalNotificationsPlugin plugin;

  /// Texts in the app's language; main() points it at the chosen language.
  AppLocalizations Function() l10n = () =>
      lookupAppLocalizations(const Locale('en'));

  /// The signed-in user's reminders (null when signed out); main() connects
  /// it to the data store.
  Box<Reminder>? Function() reminderBox = () => null;

  /// Called when the user taps a notification that should open a screen
  /// (the daily tracking reminder); main() connects it to the router.
  void Function(String payload)? onOpen;

  /// Payloads of notifications that have their own scheduler, so
  /// [rescheduleAll] leaves them alone.
  static const weeklySummaryPayload = 'weekly-summary';
  static const dailyTrackingPayload = 'daily-tracking';
  static const subscriptionReminderPayload = 'subscription-reminder';
  static const debtReminderPayload = 'debt-reminder';
  static const _scheduledElsewhere = {
    weeklySummaryPayload,
    dailyTrackingPayload,
    subscriptionReminderPayload,
    debtReminderPayload,
  };

  /// Taps that open a screen (see main.dart).
  static const _opensScreen = {
    dailyTrackingPayload,
    subscriptionReminderPayload,
    debtReminderPayload,
  };

  Future<void> init() async {
    tz_data.initializeTimeZones();

    final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
    final String currentTimeZone = info.identifier;
    setLocalLocation(tz.getLocation(currentTimeZone));

    // A white-on-transparent icon (res/drawable/ic_notification.xml). The
    // former '@mipmap/launcher_icon' didn't exist, which makes the plugin
    // fail to initialise, before the app is even shown.
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );

    // Don't ask for permission at launch: requestPermission() asks when the
    // user actually schedules a reminder, so the prompt makes sense.
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) async {
        final String? payload = response.payload;

        if (_opensScreen.contains(payload)) {
          onOpen?.call(payload!);
        } else if (payload != null) {
          final box = reminderBox();
          if (box == null) return;
          final reminders = box.values.toList();

          final index = reminders.indexWhere(
            (reminder) => reminder.id == payload,
          );

          if (index >= 0) {
            final tapped = reminders[index];
            if (tapped.option == FrequencyOptions.once) {
              await box.putAt(index, tapped.copyWith(isActive: false));
            }
          }
        }
      },
    );
  }

  /// Payload of the notification that launched the app, if any (taps on a
  /// notification while the app was closed don't reach the callback above).
  Future<String?> launchPayload() async {
    final details = await plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details!.notificationResponse?.payload;
  }

  /// Asks the OS for permission to show notifications (Android 13+, iOS).
  /// The system only shows the prompt once; later calls return the answer.
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? true;
    }

    if (Platform.isIOS) {
      final ios = plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return true;
  }

  Future<void> scheduleReminder(Reminder reminder) async {
    await cancelReminder(reminder.id);
    await requestPermission();

    switch (reminder.option) {
      case FrequencyOptions.once:
        await _scheduleOnce(reminder);
      case FrequencyOptions.daily:
        await _scheduleRepeating(
          reminder,
          NotificationUtils.nextDailyDate(reminder.date, reminder.time),
          DateTimeComponents.time,
        );
      case FrequencyOptions.weekly:
        await _scheduleRepeating(
          reminder,
          NotificationUtils.nextWeeklyDate(reminder.date, reminder.time),
          DateTimeComponents.dayOfWeekAndTime,
        );
      case FrequencyOptions.monthly:
        await _scheduleRepeating(
          reminder,
          NotificationUtils.nextMonthlyDate(reminder.date, reminder.time),
          DateTimeComponents.dayOfMonthAndTime,
        );
    }
  }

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
      androidScheduleMode: await _scheduleMode(),
      payload: weeklySummaryPayload,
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
      androidScheduleMode: await _scheduleMode(),
      payload: dailyTrackingPayload,
    );
  }

  /// Replaces every pending subscription / debt reminder by [reminders].
  Future<void> schedulePaymentReminders(
    List<PaymentReminder> reminders,
    AppLocalizations texts,
  ) async {
    for (final pending in await plugin.pendingNotificationRequests()) {
      if (pending.payload == subscriptionReminderPayload ||
          pending.payload == debtReminderPayload) {
        await plugin.cancel(id: pending.id);
      }
    }
    if (reminders.isEmpty || !await requestPermission()) return;

    final mode = await _scheduleMode();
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
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: mode,
        payload: reminder.kind == PaymentReminderKind.subscription
            ? subscriptionReminderPayload
            : debtReminderPayload,
      );
    }
  }

  Future<void> cancel(int id) => plugin.cancel(id: id);

  /// On sign-out: the next user must not get the previous one's reminders.
  Future<void> cancelAll() => plugin.cancelAll();

  /// Makes the OS schedule match the stored reminders: clears every pending
  /// notification except those with their own scheduler (weekly recap,
  /// daily tracking reminder), then schedules the active reminders again. Run at startup, it also replaces notifications
  /// scheduled by older app versions with other ids.
  Future<void> rescheduleAll(Iterable<Reminder> reminders) async {
    for (final pending in await plugin.pendingNotificationRequests()) {
      if (!_scheduledElsewhere.contains(pending.payload)) {
        await plugin.cancel(id: pending.id);
      }
    }
    for (final reminder in reminders.where((r) => r.isActive)) {
      await scheduleReminder(reminder);
    }
  }

  Future<void> cancelReminder(String id) async {
    await plugin.cancel(id: NotificationUtils.notificationId(id));
  }

  Future<void> _scheduleOnce(Reminder reminder) async {
    final scheduledDate = NotificationUtils.toTZDateTime(
      reminder.date,
      reminder.time,
    );

    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    await plugin.zonedSchedule(
      id: NotificationUtils.notificationId(reminder.id),
      title: reminder.name,
      body: reminder.comment,
      scheduledDate: scheduledDate,
      notificationDetails: NotificationUtils.notificationDetails(l10n()),
      androidScheduleMode: await _scheduleMode(),
      payload: reminder.id,
    );
  }

  /// [firstDate] must not be in the past (see NotificationUtils), then the OS
  /// repeats it on every match of [repeat].
  Future<void> _scheduleRepeating(
    Reminder reminder,
    DateTime firstDate,
    DateTimeComponents repeat,
  ) async {
    await plugin.zonedSchedule(
      id: NotificationUtils.notificationId(reminder.id),
      scheduledDate: NotificationUtils.toTZDateTime(
        firstDate,
        TimeOfDay.fromDateTime(firstDate),
      ),
      title: reminder.name,
      body: reminder.comment,
      notificationDetails: NotificationUtils.notificationDetails(l10n()),
      androidScheduleMode: await _scheduleMode(),
      matchDateTimeComponents: repeat,
      payload: reminder.id,
    );
  }

  /// Exact delivery needs the "Alarms & reminders" permission, which users
  /// can deny on Android 14+. Without it, exact scheduling throws, so we fall
  /// back to inexact delivery (may be a few minutes late).
  Future<AndroidScheduleMode> _scheduleMode() async {
    if (!Platform.isAndroid) return AndroidScheduleMode.exactAllowWhileIdle;

    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final canScheduleExact =
        await android?.canScheduleExactNotifications() ?? false;

    return canScheduleExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(FlutterLocalNotificationsPlugin());
});
