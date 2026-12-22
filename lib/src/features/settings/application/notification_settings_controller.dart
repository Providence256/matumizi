import 'package:matumizi/src/features/settings/data/notification_settings_repository.dart';
import 'package:matumizi/src/features/settings/domain/notification_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_settings_controller.g.dart';

/// The notification choices in use, read by Settings and by the services
/// that send those notifications.
@Riverpod(keepAlive: true, name: 'notificationSettingsProvider')
class NotificationSettingsController extends _$NotificationSettingsController {
  @override
  NotificationSettings build() =>
      ref.watch(notificationSettingsRepositoryProvider).load();

  NotificationSettingsRepository get _repository =>
      ref.read(notificationSettingsRepositoryProvider);

  Future<void> setBudgetAlerts(bool enabled) async {
    state = state.copyWith(budgetAlerts: enabled);
    await _repository.saveBudgetAlerts(enabled);
  }

  Future<void> setWeeklySummary(bool enabled) async {
    state = state.copyWith(weeklySummary: enabled);
    await _repository.saveWeeklySummary(enabled);
  }

  Future<void> setPaymentReminders(bool enabled) async {
    state = state.copyWith(paymentReminders: enabled);
    await _repository.savePaymentReminders(enabled);
  }
}
