import 'package:expense_tracker/features/reminder/data/reminder_repository.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/domain/reminder_form_data.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';
import 'package:expense_tracker/service/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

class ReminderSaveProvider extends StateNotifier<AsyncValue<void>> {
  ReminderSaveProvider({
    required ReminderRepository repository,
    required String Function() generatedId,
    required NotificationService notificationService,
  }) : _reminderRepo = repository,
       _generatedId = generatedId,
       _notificationService = notificationService,
       super(AsyncValue.data(null));

  final ReminderRepository _reminderRepo;
  final String Function() _generatedId;
  final NotificationService _notificationService;

  Future<void> addOrEditReminder(ReminderFormData formData) async {
    if (!formData.isValid) {
      state = AsyncValue.error(formData.validationError!, StackTrace.current);

      return;
    }

    state = AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final id = formData.id ?? _generatedId();
      final reminder = formData.toReminder(id);

      await _reminderRepo.addOrEditReminder(reminder);

      // Also cancels the old schedule when an edit turns the reminder off.
      await _handleNotification(reminder);
    });
  }

  Future<void> deleteReminder(Reminder reminder) async {
    await _reminderRepo.deleteReminder(reminder);
    await _notificationService.cancelReminder(reminder.id);
  }

  Future<void> toggleReminder(Reminder reminder) async {
    final updated = reminder.copyWith(isActive: !reminder.isActive);
    await _reminderRepo.toggleReminder(updated);

    await _handleNotification(updated);
  }

  Future<void> checkAndDeactivateOnceReminders(List<Reminder> reminders) async {
    final now = DateTime.now();

    for (final reminder in reminders) {
      if (!reminder.isActive) continue;

      if (reminder.option != FrequencyOptions.once) continue;

      final scheduledDateTime = DateTime(
        reminder.date.year,
        reminder.date.month,
        reminder.date.day,
        reminder.time.hour,
        reminder.time.minute,
      );

      if (scheduledDateTime.isBefore(now)) {
        final updated = reminder.copyWith(isActive: false);
        await _reminderRepo.toggleReminder(updated);
      }
    }
  }

  void reset() {
    state = AsyncValue.data(null);
  }

  Future<void> _handleNotification(Reminder reminder) async {
    if (reminder.isActive) {
      await _notificationService.scheduleReminder(reminder);
    } else {
      await _notificationService.cancelReminder(reminder.id);
    }
  }
}

final reminderSaveProvider =
    StateNotifierProvider.autoDispose<ReminderSaveProvider, AsyncValue<void>>((
      ref,
    ) {
      final reminderRepo = ref.read(reminderRepositoryProvider);
      final notificationService = ref.read(notificationServiceProvider);
      return ReminderSaveProvider(
        repository: reminderRepo,
        generatedId: () => Uuid().v1(),
        notificationService: notificationService,
      );
    });
