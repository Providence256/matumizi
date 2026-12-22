import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/settings/domain/notification_settings.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Stored in the user's `flags` box, all on by default. Without a box
/// (signed out) it reads the defaults and saves nothing.
class NotificationSettingsRepository {
  NotificationSettingsRepository(this._flags);

  static const budgetAlertsKey = 'budgetAlertsEnabled';
  static const weeklySummaryKey = 'weeklySummaryEnabled';
  static const paymentRemindersKey = 'paymentRemindersEnabled';

  final Box<bool>? _flags;

  NotificationSettings load() => NotificationSettings(
    budgetAlerts: _flags?.get(budgetAlertsKey) ?? true,
    weeklySummary: _flags?.get(weeklySummaryKey) ?? true,
    paymentReminders: _flags?.get(paymentRemindersKey) ?? true,
  );

  Future<void> saveBudgetAlerts(bool enabled) async =>
      _flags?.put(budgetAlertsKey, enabled);

  Future<void> saveWeeklySummary(bool enabled) async =>
      _flags?.put(weeklySummaryKey, enabled);

  Future<void> savePaymentReminders(bool enabled) async =>
      _flags?.put(paymentRemindersKey, enabled);
}

final notificationSettingsRepositoryProvider =
    Provider<NotificationSettingsRepository>(
      // Per user: each account keeps its own choices. Still read for a
      // moment after sign-out by the Settings screen being closed.
      (ref) => NotificationSettingsRepository(
        ref.watch(sessionProvider) == null
            ? null
            : userBox<bool>(ref, HiveDataStore.flagBoxName),
      ),
    );
