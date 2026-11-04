import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/empty_screen_widget.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/features/reminder/data/reminder_repository.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/domain/reminder_save_provider.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/daily_tracking_card.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_card.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: DailyTrackingCard(),
          ),
          remindersList.when(
            data: (reminders) {
              return Expanded(
                child: reminders.isEmpty
                    // Scrolls, and stays clear of the "New reminder" button.
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                        child: EmptyScreenWidget(
                          title: context.l10n.noRemindersYet,
                          subTitle: context.l10n.noRemindersSubtitle,
                          icon: Icons.notifications_none_rounded,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: reminders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final reminder = reminders[index];
                          return ReminderCard(
                            reminder: reminder,
                            onToggle: () async {
                              final isPast = _isReminderInPast(reminder);

                              if (isPast) {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => CustomAlertDialog(
                                    title: context.l10n.reminderExpired,
                                    subTitle:
                                        context.l10n.reminderExpiredMessage,
                                    icon: Iconsax.notification,
                                    actionTitle: context.l10n.yes,
                                    onPressed: () => context.pop(true),
                                  ),
                                );

                                if (confirm == true && context.mounted) {
                                  context.pushNamed(
                                    AppRoute.addReminder.name,
                                    extra: reminder,
                                  );
                                }

                                return;
                              }
                              ref
                                  .read(reminderSaveProvider.notifier)
                                  .toggleReminder(reminder);
                            },
                            onDelete: () => ref
                                .read(reminderSaveProvider.notifier)
                                .deleteReminder(reminder),
                            onTap: () => context.pushNamed(
                              AppRoute.addReminder.name,
                              extra: reminder,
                            ),
                          );
                        },
                      ),
              );
            },
            error: (e, st) =>
                Center(child: Text(errorMessage(e, context.l10n))),
            loading: () => SkeletonList.cards(count: 3, height: 80),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(AppRoute.addReminder.name),
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add),
        label: Text(
          context.l10n.newReminder,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  bool _isReminderInPast(Reminder reminder) {
    final reminderDateTime = DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      reminder.time.hour,
      reminder.time.minute,
    );

    return reminderDateTime.isBefore(DateTime.now());
  }
}
