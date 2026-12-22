import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:intl/intl.dart';

/// A reminder in the list: its name and when it rings, on two lines, with
/// its switch. Tap to edit, swipe left to delete. Sits in a card shared
/// with the other reminders (see ReminderScreen).
class ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const ReminderCard({
    required this.reminder,
    required this.onToggle,
    required this.onDelete,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = reminder.isActive;
    final palette = context.palette;
    final iconColor = isActive
        ? Theme.of(context).colorScheme.primary
        : palette.neutral;

    return Dismissible(
      key: Key(reminder.id),
      direction: DismissDirection.endToStart,
      // The shared card clips it: no corners of its own.
      background: ColoredBox(
        color: palette.dangerVivid,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Icon(Iconsax.trash, color: palette.onAccent),
          ),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Material(
        color: palette.card,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              spacing: 12,
              children: [
                // Only the texts and icon fade when off: the switch stays
                // clear.
                Expanded(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: isActive ? 1 : 0.55,
                    child: Row(
                      spacing: 12,
                      children: [
                        ReminderIcon(
                          icon: isActive
                              ? Iconsax.notification
                              : Iconsax.notification_bing,
                          color: iconColor,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                reminder.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.reminderName,
                              ),
                              Text(
                                reminderSchedule(context, reminder),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.itemMuted,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ReminderSwitch(value: isActive, onChanged: (_) => onToggle()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// When it rings, in one line, with only what matters for its frequency:
/// "11 déc. 2026 · 09:30", "Chaque jour · 09:30",
/// "Chaque semaine · jeudi · 09:30", "Chaque mois · le 11 · 09:30".
String reminderSchedule(BuildContext context, Reminder reminder) {
  final l10n = context.l10n;
  final date = reminder.date;
  final time = reminder.time.format(context);
  return switch (reminder.option) {
    FrequencyOptions.once => [DateFormat.yMMMd().format(date), time],
    FrequencyOptions.daily => [reminder.option.label(l10n), time],
    FrequencyOptions.weekly => [
      reminder.option.label(l10n),
      DateFormat.EEEE().format(date),
      time,
    ],
    FrequencyOptions.monthly => [
      reminder.option.label(l10n),
      l10n.reminderMonthDay(date.day),
      time,
    ],
  }.join(' · ');
}

/// The tinted square with a reminder's icon.
class ReminderIcon extends StatelessWidget {
  const ReminderIcon({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: context.palette.tint(color, Tint.badge),
        borderRadius: BorderRadius.circular(context.shapes.badge),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

/// The card holding a group of rows, with a thin line between them.
class ReminderGroup extends StatelessWidget {
  const ReminderGroup({super.key, required this.children});

  final List<Widget> children;

  /// Row padding (14) + icon (40) + gap (12): lines start under the texts.
  static const dividerIndent = 66.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Rows (and the swipe-to-delete background) clipped to the corners,
    // under the border.
    return OutlinedSurface(
      color: palette.card,
      radius: context.shapes.card,
      side: BorderSide(color: palette.cardBorder),
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              ColoredBox(
                color: palette.card,
                child: Divider(
                  height: 1,
                  thickness: 1,
                  indent: dividerIndent,
                  color: palette.hairline,
                ),
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// The on/off switch of a row, a little smaller than the default one so it
/// doesn't outweigh the name.
class ReminderSwitch extends StatelessWidget {
  const ReminderSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.85,
      child: Switch.adaptive(
        value: value,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        onChanged: onChanged,
      ),
    );
  }
}
