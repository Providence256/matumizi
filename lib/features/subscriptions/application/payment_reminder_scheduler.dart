import 'dart:async';

import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/debts/data/debts_repository.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/recurring/data/recurring_repository.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/features/settings/data/app_preferences.dart';
import 'package:expense_tracker/features/settings/data/notification_settings.dart';
import 'package:expense_tracker/features/subscriptions/domain/payment_reminders.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/persistence/session.dart';
import 'package:expense_tracker/service/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Keeps the subscription and debt reminders scheduled: rebuilt from the
/// data each time a series, a debt, a repayment, the setting or the
/// language changes (a paid-back debt loses its reminder).
class PaymentReminderScheduler {
  PaymentReminderScheduler({
    required bool Function() enabled,
    required List<PaymentReminder> Function() planned,
    required Future<void> Function(List<PaymentReminder>) schedule,
  }) : _enabled = enabled,
       _planned = planned,
       _schedule = schedule;

  final bool Function() _enabled;
  final List<PaymentReminder> Function() _planned;
  final Future<void> Function(List<PaymentReminder>) _schedule;

  Future<void> reschedule() async {
    try {
      // An empty list clears what was scheduled.
      await _schedule(_enabled() ? _planned() : const []);
    } catch (e) {
      debugPrint('Payment reminder scheduling failed: $e');
    }
  }

  /// Reschedules now, then after every burst of [changes].
  StreamSubscription<void> start(Stream<void> changes) {
    unawaited(reschedule());
    Timer? debounce;
    return changes.listen((_) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 800), reschedule);
    });
  }
}

/// Kept alive from main(); rebuilt for each signed-in user. Null when
/// signed out.
final paymentReminderSchedulerProvider = Provider<PaymentReminderScheduler?>((
  ref,
) {
  if (ref.watch(sessionProvider) == null) return null;
  final recurring = ref.watch(recurringRepositoryProvider);
  final debts = ref.watch(debtsRepositoryProvider);
  final categories = ref.watch(categoryRepositoryProvider);
  final notifications = ref.watch(notificationServiceProvider);

  final scheduler = PaymentReminderScheduler(
    enabled: () => ref.read(notificationSettingsProvider).paymentReminders,
    planned: () {
      final l10n = ref.read(appLocalizationsProvider);
      final byId = {for (final c in categories.getAll()) c.id: c};
      return plannedPaymentReminders(
        series: recurring.getAll(),
        debts: debts.getAll(),
        nameOf: (s) {
          final comment = s.comment?.trim() ?? '';
          if (comment.isNotEmpty) return comment;
          return byId[s.categoryId]?.displayTitle(l10n) ?? '';
        },
        l10n: l10n,
        now: DateTime.now(),
      );
    },
    schedule: (reminders) => notifications.schedulePaymentReminders(
      reminders,
      ref.read(appLocalizationsProvider),
    ),
  );

  final changes = StreamController<void>();
  final subscriptions = [
    userBox<RecurringTransaction>(ref, HiveDataStore.recurringBoxName).watch(),
    userBox<Debt>(ref, HiveDataStore.debtBoxName).watch(),
    userBox<DebtPayment>(ref, HiveDataStore.debtPaymentBoxName).watch(),
    // The on/off switch.
    userBox<bool>(ref, HiveDataStore.flagBoxName).watch(),
    // The language (texts of the notifications).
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
