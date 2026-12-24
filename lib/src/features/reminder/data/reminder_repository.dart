import 'package:clock/clock.dart';
import 'package:matumizi/src/features/reminder/domain/reminder_order.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/adapters.dart';

class ReminderRepository {
  ReminderRepository(this._box);

  final Box<Reminder> _box;

  List<Reminder> getAll() => _box.values.toList();

  Stream<List<Reminder>> watchAllReminders() async* {
    yield getAll();

    await for (final _ in _box.watch()) {
      yield getAll();
    }
  }

  Future<void> addOrEditReminder(Reminder reminder) async {
    final index = getAll().indexWhere((r) => r.id == reminder.id);

    if (index >= 0) {
      await _box.putAt(index, reminder);
    } else {
      await _box.add(reminder);
    }
  }

  Future<void> deleteReminder(Reminder reminder) async {
    final index = getAll().indexWhere((r) => r.id == reminder.id);

    if (index >= 0) {
      await _box.deleteAt(index);
    }
  }

  Future<void> toggleReminder(Reminder reminder) async {
    final index = getAll().indexWhere((r) => r.id == reminder.id);
    if (index >= 0) {
      await _box.putAt(index, reminder);
    }
  }

  Future<void> syncRemindersStates() async {
    final now = clock.now();
    final reminders = _box.values
        .where((r) => r.isActive && r.option == FrequencyOptions.once)
        .toList();

    for (final reminder in reminders) {
      final scheduledDateTime = DateTime(
        reminder.date.year,
        reminder.date.month,
        reminder.date.day,
        reminder.time.hour,
        reminder.time.minute,
      );

      if (scheduledDateTime.isBefore(now)) {
        final updated = reminder.copyWith(isActive: false);

        await _box.putAt(getAll().indexOf(reminder), updated);
      }
    }
  }
}

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final box = userBox<Reminder>(ref, HiveDataStore.reminderBoxName);

  return ReminderRepository(box);
});

final reminderListProvider = StreamProvider.autoDispose<List<Reminder>>((ref) {
  final reminderRepo = ref.watch(reminderRepositoryProvider);

  reminderRepo.syncRemindersStates();
  // Soonest first, not in the order they were created.
  return reminderRepo.watchAllReminders().map(
    (reminders) => sortReminders(reminders, clock.now()),
  );
});

final remindersProvider = Provider<List<Reminder>>((ref) {
  final reminderRepo = ref.watch(reminderRepositoryProvider);

  return reminderRepo.getAll();
});
