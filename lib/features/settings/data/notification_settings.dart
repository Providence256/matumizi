import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/persistence/session.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';

class NotificationSettings {
  const NotificationSettings({
    this.budgetAlerts = true,
    this.weeklySummary = true,
    this.paymentReminders = true,
  });

  /// Notify when an expense pushes a budget to 80% or over its limit.
  final bool budgetAlerts;

  /// Sunday-evening recap of every budget.
  final bool weeklySummary;

  /// The day before a subscription is charged, and on a debt's due date.
  final bool paymentReminders;

  NotificationSettings copyWith({
    bool? budgetAlerts,
    bool? weeklySummary,
    bool? paymentReminders,
  }) => NotificationSettings(
    budgetAlerts: budgetAlerts ?? this.budgetAlerts,
    weeklySummary: weeklySummary ?? this.weeklySummary,
    paymentReminders: paymentReminders ?? this.paymentReminders,
  );
}

/// Stored in the existing `flags` box, both on by default. Without a box
/// (signed out) it holds the defaults and saves nothing.
class NotificationSettingsController
    extends StateNotifier<NotificationSettings> {
  NotificationSettingsController(this._flags)
    : super(
        NotificationSettings(
          budgetAlerts: _flags?.get(budgetAlertsKey) ?? true,
          weeklySummary: _flags?.get(weeklySummaryKey) ?? true,
          paymentReminders: _flags?.get(paymentRemindersKey) ?? true,
        ),
      );

  static const budgetAlertsKey = 'budgetAlertsEnabled';
  static const weeklySummaryKey = 'weeklySummaryEnabled';
  static const paymentRemindersKey = 'paymentRemindersEnabled';

  final Box<bool>? _flags;

  Future<void> setBudgetAlerts(bool enabled) async {
    state = state.copyWith(budgetAlerts: enabled);
    await _flags?.put(budgetAlertsKey, enabled);
  }

  Future<void> setWeeklySummary(bool enabled) async {
    state = state.copyWith(weeklySummary: enabled);
    await _flags?.put(weeklySummaryKey, enabled);
  }

  Future<void> setPaymentReminders(bool enabled) async {
    state = state.copyWith(paymentReminders: enabled);
    await _flags?.put(paymentRemindersKey, enabled);
  }
}

final notificationSettingsProvider =
    StateNotifierProvider<NotificationSettingsController, NotificationSettings>(
      // Per user: each account keeps its own choices. Still read for a
      // moment after sign-out by the Settings screen being closed.
      (ref) => NotificationSettingsController(
        ref.watch(sessionProvider) == null
            ? null
            : userBox<bool>(ref, HiveDataStore.flagBoxName),
      ),
    );
