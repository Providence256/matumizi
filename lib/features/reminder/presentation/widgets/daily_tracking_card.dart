import 'package:expense_tracker/features/reminder/data/daily_reminder_settings.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// The built-in "don't forget your expenses" reminder: a switch, and a tap
/// to change its time.
class DailyTrackingCard extends ConsumerWidget {
  const DailyTrackingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final settings = ref.watch(dailyReminderSettingsProvider);
    final controller = ref.read(dailyReminderSettingsProvider.notifier);
    final primary = theme.colorScheme.primary;

    return Material(
      color: reminderCardColor(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final time = await showTimePicker(
            context: context,
            initialTime: settings.time,
            helpText: l10n.changeTime,
          );
          if (time != null) await controller.setTime(time);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          // The description gets the full width under the title: long
          // French text no longer squeezes between the icon and the switch.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Row(
                spacing: 14,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Iconsax.receipt_edit, color: primary),
                  ),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.dailyReminderCardTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            l10n.builtIn,
                            style: theme.textTheme.labelSmall!.copyWith(
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: settings.enabled,
                    onChanged: controller.setEnabled,
                  ),
                ],
              ),
              Text(
                l10n.dailyReminderCardSubtitle(settings.time.format(context)),
                style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card background that stays readable in dark mode.
Color reminderCardColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? Colors.white.withValues(alpha: 0.06)
    : Colors.white;
