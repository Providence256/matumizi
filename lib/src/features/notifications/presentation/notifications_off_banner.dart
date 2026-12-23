import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/notifications/application/notification_permission.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// "Notifications are off" with a button to the phone's settings, on the
/// screens whose settings need them (reminders, notification settings).
/// Nothing while they are allowed or not known yet. The system asks only
/// once (twice on Android): after a refusal, the settings are the only way.
class NotificationsOffBanner extends ConsumerWidget {
  const NotificationsOffBanner({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(notificationsEnabledProvider).value ?? true;
    if (enabled) return const SizedBox.shrink();

    final l10n = context.l10n;
    return Padding(
      padding: padding,
      child: Semantics(
        container: true,
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.card,
            borderRadius: BorderRadius.circular(context.shapes.card),
            border: Border.all(color: context.palette.warning),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Icon(
                      Iconsax.notification_bing,
                      color: context.palette.warning,
                    ),
                    Expanded(
                      child: Text(
                        l10n.notificationsOff,
                        style: context.textStyles.itemMuted,
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () =>
                        ref.read(openNotificationSettingsProvider)(),
                    child: Text(l10n.notificationsTurnOn),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
