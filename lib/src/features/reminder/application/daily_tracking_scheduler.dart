import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'dart:async';

import 'package:matumizi/src/features/notifications/data/notification_utils.dart';
import 'package:matumizi/src/features/reminder/application/daily_reminder_settings_controller.dart';
import 'package:matumizi/src/features/reminder/domain/daily_reminder_settings.dart';
import 'package:matumizi/src/features/reminder/domain/daily_tracking.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Keeps the "don't forget your expenses" reminder scheduled on the coming
/// days that have no transaction yet.
///
/// The OS can't check a condition when the notification fires, so it is
/// scheduled one day at a time and rescheduled whenever transactions change:
/// recording an expense today removes today's reminder.
class DailyTrackingScheduler {
  DailyTrackingScheduler({
    required DailyReminderSettings Function() settings,
    required List<Transaction> Function() transactions,
    required AppLocalizations Function() l10n,
    required Future<void> Function(int id, DateTime at, AppLocalizations l10n)
    schedule,
    required Future<void> Function(int id) cancel,
    DateTime Function()? clock,
    ErrorLogger logger = const ErrorLogger(),
  }) : _logger = logger,
       _settings = settings,
       _transactions = transactions,
       _l10n = l10n,
       _schedule = schedule,
       _cancel = cancel,
       _clock = clock ?? DateTime.now;

  final ErrorLogger _logger;

  /// Days scheduled in advance, so two weeks without opening the app still
  /// get reminders.
  static const daysAhead = 14;

  static final ids = [
    for (var i = 0; i < daysAhead; i++)
      NotificationUtils.notificationId('daily-tracking-$i'),
  ];

  final DailyReminderSettings Function() _settings;
  final List<Transaction> Function() _transactions;
  final AppLocalizations Function() _l10n;
  final Future<void> Function(int, DateTime, AppLocalizations) _schedule;
  final Future<void> Function(int) _cancel;
  final DateTime Function() _clock;

  Future<void> reschedule() async {
    try {
      for (final id in ids) {
        await _cancel(id);
      }
      final settings = _settings();
      if (!settings.enabled) return;

      final dates = dailyTrackingDates(
        now: _clock(),
        time: settings.time,
        transactionDates: _transactions().map((t) => t.date),
        days: daysAhead,
      );
      final l10n = _l10n();
      for (var i = 0; i < dates.length; i++) {
        await _schedule(ids[i], dates[i], l10n);
      }
    } catch (e, st) {
      _logger.logError(e, st, message: 'Daily reminder scheduling failed');
    }
  }

  /// Reschedules now, then after every burst of [changes].
  StreamSubscription<void> start(Stream<void> changes) {
    unawaited(reschedule());
    Timer? debounce;
    return changes.listen((_) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 500), reschedule);
    });
  }
}

/// Kept alive from main(); starts listening to the data it depends on, and
/// is rebuilt for each signed-in user. Null when signed out.
final dailyTrackingSchedulerProvider = Provider<DailyTrackingScheduler?>((ref) {
  if (ref.watch(sessionProvider) == null) return null;
  final transactions = ref.watch(transactionRepositoryProvider);
  final notifications = ref.watch(notificationServiceProvider);

  final scheduler = DailyTrackingScheduler(
    logger: ref.watch(errorLoggerProvider),
    settings: () => ref.read(dailyReminderSettingsProvider),
    transactions: transactions.getAll,
    l10n: () => ref.read(appLocalizationsProvider),
    schedule: notifications.scheduleDailyTrackingReminder,
    cancel: notifications.cancel,
  );

  final changes = StreamController<void>();
  final subscriptions = [
    userBox<Transaction>(ref, HiveDataStore.transactionBoxName).watch(),
    // Enabled flag, time and language (the text) all live there.
    Hive.box<String>(HiveDataStore.preferencesBoxName).watch(),
  ].map((stream) => stream.listen((_) => changes.add(null))).toList();
  final started = scheduler.start(changes.stream);

  ref.onDispose(() {
    for (final subscription in subscriptions) {
      subscription.cancel();
    }
    started.cancel();
    changes.close();
  });
  return scheduler;
});
