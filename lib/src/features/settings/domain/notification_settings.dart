/// Which automatic notifications the user wants (Settings > Notifications).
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
