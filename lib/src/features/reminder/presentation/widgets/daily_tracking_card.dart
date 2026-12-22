import 'package:matumizi/src/features/reminder/application/daily_reminder_settings_controller.dart';
import 'package:matumizi/src/features/reminder/presentation/widgets/reminder_card.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// The built-in "don't forget your expenses" reminder, in the same style as
/// the user's reminders: a switch, and a tap to change its time.
class DailyTrackingCard extends ConsumerWidget {
  const DailyTrackingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(dailyReminderSettingsProvider);
    final controller = ref.read(dailyReminderSettingsProvider.notifier);

    return ReminderGroup(
      children: [
        Material(
          color: context.palette.card,
          child: InkWell(
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: settings.time,
                helpText: l10n.changeTime,
              );
              if (time != null) await controller.setTime(time);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              child: Row(
                spacing: 12,
                children: [
                  ReminderIcon(
                    icon: Iconsax.receipt_edit,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          l10n.dailyReminderCardTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.reminderName,
                        ),
                        Text(
                          l10n.dailyReminderCardSubtitle(
                            settings.time.format(context),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.itemMuted,
                        ),
                      ],
                    ),
                  ),
                  ReminderSwitch(
                    value: settings.enabled,
                    onChanged: controller.setEnabled,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
