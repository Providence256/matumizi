import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/empty_screen_widget.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/notifications/presentation/notifications_off_banner.dart';
import 'package:matumizi/src/features/reminder/data/reminder_repository.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/presentation/reminder_save_provider.dart';
import 'package:matumizi/src/features/reminder/presentation/widgets/daily_tracking_card.dart';
import 'package:matumizi/src/features/reminder/presentation/widgets/reminder_card.dart';
import 'package:matumizi/src/features/reminder/presentation/widgets/section_label.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class ReminderScreen extends ConsumerWidget {
  const ReminderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final remindersList = ref.watch(reminderListProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: AppBarTitle(
          context.l10n.remindersTitle,
          style: theme.textTheme.headlineSmall,
        ),
      ),
      // Everything scrolls together, clear of the "New reminder" button.
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          // Notifications refused: no reminder would show.
          const NotificationsOffBanner(padding: EdgeInsets.only(bottom: 16)),
          const DailyTrackingCard(),
          ...remindersList.when(
            data: (reminders) => reminders.isEmpty
                ? [
                    const SizedBox(height: 40),
                    EmptyScreenWidget(
                      title: context.l10n.noRemindersYet,
                      subTitle: context.l10n.noRemindersSubtitle,
                      icon: Icons.notifications_none_rounded,
                    ),
                  ]
                : [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
                      child: SectionLabel(text: context.l10n.yourReminders),
                    ),
                    ReminderGroup(
                      children: [
                        for (final reminder in reminders)
                          ReminderCard(
                            reminder: reminder,
                            onToggle: () => _toggle(context, ref, reminder),
                            onDelete: () => ref
                                .read(reminderSaveProvider.notifier)
                                .deleteReminder(reminder),
                            onTap: () => context.pushNamed(
                              AppRoute.addReminder.name,
                              extra: reminder,
                            ),
                          ),
                      ],
                    ),
                  ],
            error: (e, st) => [
              const SizedBox(height: 40),
              Center(child: Text(errorMessage(e, context.l10n))),
            ],
            loading: () => [
              const SizedBox(height: 24),
              SkeletonList.cards(count: 3, height: 64),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(AppRoute.addReminder.name),
        foregroundColor: context.palette.onAccent,
        elevation: 3,
        icon: const Icon(Iconsax.add),
        label: Text(
          context.l10n.newReminder,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  /// Turns it on or off. A one-time reminder already past can't ring:
  /// offers to pick a new date instead.
  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    Reminder reminder,
  ) async {
    if (_isReminderInPast(reminder)) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => CustomAlertDialog(
          title: context.l10n.reminderExpired,
          subTitle: context.l10n.reminderExpiredMessage,
          icon: Iconsax.notification,
          actionTitle: context.l10n.yes,
          onPressed: () => context.pop(true),
        ),
      );
      if (confirm == true && context.mounted) {
        await context.pushNamed(AppRoute.addReminder.name, extra: reminder);
      }
      return;
    }
    await ref.read(reminderSaveProvider.notifier).toggleReminder(reminder);
  }

  bool _isReminderInPast(Reminder reminder) {
    final reminderDateTime = DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      reminder.time.hour,
      reminder.time.minute,
    );

    return reminderDateTime.isBefore(clock.now());
  }
}
