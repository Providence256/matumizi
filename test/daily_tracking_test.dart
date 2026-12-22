import 'dart:typed_data';

import 'package:matumizi/src/features/reminder/application/daily_tracking_scheduler.dart';
import 'package:matumizi/src/features/reminder/application/daily_reminder_settings_controller.dart';
import 'package:matumizi/src/features/reminder/domain/daily_reminder_settings.dart';
import 'package:matumizi/src/features/reminder/domain/daily_tracking.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/reminder/data/daily_reminder_settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'helpers/l10n.dart';

const eight = TimeOfDay(hour: 20, minute: 0);

Transaction tx(DateTime date) => Transaction(
  id: '$date',
  categoryId: 'food',
  type: TransactionType.expense,
  date: date,
  accountId: 'acc',
  accountCurrency: Currency(code: 'USD', name: 'US Dollar'),
  amountInAccountCurr: 10,
);

void main() {
  group('dailyTrackingDates', () {
    test('starts today when the time is still ahead', () {
      final dates = dailyTrackingDates(
        now: DateTime(2026, 10, 21, 9),
        time: eight,
        transactionDates: const [],
        days: 3,
      );
      expect(dates, [
        DateTime(2026, 10, 21, 20),
        DateTime(2026, 10, 22, 20),
        DateTime(2026, 10, 23, 20),
      ]);
    });

    test('starts tomorrow once the time has passed', () {
      final dates = dailyTrackingDates(
        now: DateTime(2026, 10, 21, 20, 30),
        time: eight,
        transactionDates: const [],
        days: 2,
      );
      expect(dates.first, DateTime(2026, 10, 22, 20));
    });

    test('skips days that already have a transaction', () {
      final dates = dailyTrackingDates(
        now: DateTime(2026, 10, 21, 9),
        time: eight,
        // Recorded this morning, and one dated the day after tomorrow.
        transactionDates: [DateTime(2026, 10, 21, 8), DateTime(2026, 10, 23)],
        days: 4,
      );
      expect(dates, [DateTime(2026, 10, 22, 20), DateTime(2026, 10, 24, 20)]);
    });

    test('crosses month ends', () {
      final dates = dailyTrackingDates(
        now: DateTime(2026, 10, 31, 21),
        time: eight,
        transactionDates: const [],
        days: 1,
      );
      expect(dates, [DateTime(2026, 11, 1, 20)]);
    });
  });

  group('DailyTrackingScheduler', () {
    late List<(int, DateTime)> scheduled;
    late List<int> cancelled;

    DailyTrackingScheduler scheduler({
      bool enabled = true,
      List<Transaction> transactions = const [],
    }) {
      scheduled = [];
      cancelled = [];
      return DailyTrackingScheduler(
        settings: () => DailyReminderSettings(enabled: enabled, time: eight),
        transactions: () => transactions,
        l10n: () => fr,
        schedule: (id, at, l10n) async {
          expect(l10n.dailyReminderTitle, "N'oubliez pas vos dépenses");
          scheduled.add((id, at));
        },
        cancel: (id) async => cancelled.add(id),
        clock: () => DateTime(2026, 10, 21, 9),
      );
    }

    test('recording an expense today removes today\'s reminder', () async {
      await scheduler().reschedule();
      expect(scheduled, hasLength(DailyTrackingScheduler.daysAhead));
      expect(scheduled.first.$2, DateTime(2026, 10, 21, 20));

      await scheduler(
        transactions: [tx(DateTime(2026, 10, 21, 12))],
      ).reschedule();
      expect(scheduled.first.$2, DateTime(2026, 10, 22, 20));
      expect(cancelled, DailyTrackingScheduler.ids);
    });

    test('turned off: only cancels', () async {
      await scheduler(enabled: false).reschedule();
      expect(scheduled, isEmpty);
      expect(cancelled, hasLength(DailyTrackingScheduler.daysAhead));
    });
  });

  test('settings: on at 20:00 by default, and persisted', () async {
    final box = await Hive.openBox<String>('prefs', bytes: Uint8List(0));
    // A new container reads the settings again, like an app restart.
    ProviderContainer open() {
      final container = ProviderContainer(
        overrides: [
          dailyReminderSettingsRepositoryProvider.overrideWithValue(
            DailyReminderSettingsRepository(box),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    final container = open();
    expect(container.read(dailyReminderSettingsProvider).enabled, isTrue);
    expect(container.read(dailyReminderSettingsProvider).time, eight);

    final controller = container.read(dailyReminderSettingsProvider.notifier);
    await controller.setEnabled(false);
    await controller.setTime(const TimeOfDay(hour: 7, minute: 45));

    final reloaded = open().read(dailyReminderSettingsProvider);
    expect(reloaded.enabled, isFalse);
    expect(reloaded.time, const TimeOfDay(hour: 7, minute: 45));
    await box.close();
  });
}
