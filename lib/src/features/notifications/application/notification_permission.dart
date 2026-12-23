import 'dart:developer';

import 'package:app_settings/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';

/// Whether the phone lets Matumizi show notifications. Read again each time
/// the app comes back (see [NotificationPermissionMonitor]): the user may
/// have changed it in the phone's settings meanwhile.
final notificationsEnabledProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(notificationServiceProvider).areEnabled(),
);

/// Opens Matumizi's notification settings in the phone's settings app.
final openNotificationSettingsProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => AppSettings.openAppSettings(type: AppSettingsType.notification),
);

/// Checks the notification permission at start-up and each time the app
/// comes back. When it has just been turned on, [onTurnedOn] schedules what
/// was skipped while it was off (the recaps and payment reminders are only
/// scheduled with the permission).
class NotificationPermissionMonitor {
  NotificationPermissionMonitor({
    required Future<bool> Function() areEnabled,
    required void Function() onTurnedOn,
    required void Function() onChecked,
  }) : _areEnabled = areEnabled,
       _onTurnedOn = onTurnedOn,
       _onChecked = onChecked;

  final Future<bool> Function() _areEnabled;
  final void Function() _onTurnedOn;

  /// After each check: the screens showing the permission read it again.
  final void Function() _onChecked;

  bool? _enabled;

  Future<void> check() async {
    final bool enabled;
    try {
      enabled = await _areEnabled();
    } catch (e, st) {
      // Not worth a report: checked again at the next return to the app.
      log(
        'Permission check failed',
        name: 'Notifications',
        error: e,
        stackTrace: st,
      );
      return;
    }
    if (enabled && _enabled == false) _onTurnedOn();
    _enabled = enabled;
    _onChecked();
  }
}
