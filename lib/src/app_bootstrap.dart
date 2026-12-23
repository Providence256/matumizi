import 'package:matumizi/src/exceptions/error_logger.dart';
import 'dart:async';

import 'package:matumizi/src/app.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/budget/application/weekly_summary_scheduler.dart';
import 'package:matumizi/src/features/home_widget/application/home_widget_updater.dart';
import 'package:matumizi/src/features/notifications/application/notification_permission.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/recurring/application/recurring_engine.dart';
import 'package:matumizi/src/features/reminder/application/daily_tracking_scheduler.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/subscriptions/application/payment_reminder_scheduler.dart';
import 'package:matumizi/src/routing/launch_route_handler.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/utils/startup_timer.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Starts the app, whatever its data comes from. The real services are set
/// up in app_bootstrap_firebase.dart.
///
/// 1. [initCommon] before the provider container is created;
/// 2. [createRootWidget] for runApp;
/// 3. [startServices] once the app runs.
class AppBootstrap {
  /// Steps that don't depend on where the data comes from.
  Future<void> initCommon() async {
    await timeStartupStep('Images', AppAssets.preloadSVGs);
    // Date names for every supported language (English, French).
    await timeStartupStep('Date formats', initializeDateFormatting);
  }

  Widget createRootWidget({required ProviderContainer container}) {
    return UncontrolledProviderScope(
      container: container,
      child: const MyApp(),
    );
  }

  /// What keeps running in the background of the app: reminders, recurring
  /// transactions, the home screen widget and the screens opened from a
  /// notification.
  Future<void> startServices(ProviderContainer container) async {
    // Store reviews are only asked for after a week of use.
    unawaited(container.read(reviewServiceProvider)?.recordFirstOpen());

    final launchRoutes = LaunchRouteHandler(container);
    await launchRoutes.start();

    // Keeps the home screen widget in step with the balance, the month's
    // spending, the language, sign-in and the app lock.
    final widgetUpdater = HomeWidgetUpdater(
      logger: container.read(errorLoggerProvider),
    );
    container.listen<HomeWidgetContent>(
      homeWidgetContentProvider,
      (_, content) => widgetUpdater.update(content),
      fireImmediately: true,
    );

    container.listen<String?>(sessionProvider, (_, uid) {
      if (uid == null) return;
      // Not inside this notification: the providers built on the session
      // (repositories) only see the new user once it has been delivered.
      // Reading them here gave the signed-out state and threw.
      Future(() {
        if (container.read(sessionProvider) != uid) return;
        unawaited(rescheduleReminders(container));
        unawaited(runRecurring(container));
        launchRoutes.openPending();
      });
    }, fireImmediately: true);

    // Notifications allowed again in the phone's settings: the recaps and
    // payment reminders skipped meanwhile are scheduled now.
    final notificationPermission = NotificationPermissionMonitor(
      areEnabled: container.read(notificationServiceProvider).areEnabled,
      onTurnedOn: () {
        container
          ..invalidate(weeklySummarySchedulerProvider)
          ..invalidate(dailyTrackingSchedulerProvider)
          ..invalidate(paymentReminderSchedulerProvider);
        if (container.read(sessionProvider) != null) {
          unawaited(rescheduleReminders(container));
        }
      },
      onChecked: () => container.invalidate(notificationsEnabledProvider),
    );
    unawaited(notificationPermission.check());

    // Coming back to the app (e.g. the next morning): today's rent is due.
    AppLifecycleListener(
      onResume: () {
        unawaited(runRecurring(container));
        unawaited(notificationPermission.check());
      },
    );

    // Kept alive for the whole run; they rebuild for each signed-in user.
    container.listen(weeklySummarySchedulerProvider, (_, _) {});
    container.listen(dailyTrackingSchedulerProvider, (_, _) {});
    container.listen(paymentReminderSchedulerProvider, (_, _) {});
  }

  /// Creates the occurrences of recurring series that have fallen due.
  static Future<void> runRecurring(ProviderContainer container) async {
    await container.read(recurringEngineProvider)?.run();
  }

  /// Schedules again the notifications of the open user's reminders.
  static Future<void> rescheduleReminders(ProviderContainer container) {
    final dataStore = container.read(dataStoreProvider);
    return container
        .read(notificationServiceProvider)
        .rescheduleAll(
          dataStore.box<Reminder>(HiveDataStore.reminderBoxName).values,
        );
  }
}
