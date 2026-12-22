import 'dart:async';
import 'dart:io';

import 'package:matumizi/src/features/budget/application/budget_alert_service.dart';
import 'package:matumizi/src/features/budget/application/weekly_summary_scheduler.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/budget/domain/weekly_summary.dart';
import 'package:matumizi/src/features/settings/application/notification_settings_controller.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/settings/data/notification_settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'helpers/l10n.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');

Budget budget(String name, double amount, BudgetPeriod period) => Budget(
  id: name,
  name: name,
  amount: amount,
  currency: usd,
  period: period,
  createdAt: DateTime(2026),
);

Transaction expense(DateTime date, double amount) => Transaction(
  id: '$date$amount',
  categoryId: 'food',
  type: TransactionType.expense,
  date: date,
  accountId: 'acc',
  accountCurrency: usd,
  amountInAccountCurr: amount,
);

BudgetProgress progress(Budget b, List<Transaction> txs, DateTime now) =>
    BudgetProgress.compute(
      budget: b,
      transactions: txs,
      now: now,
      toBudgetCurrency: (t) => t.amountInAccountCurr,
    );

void main() {
  group('nextWeeklySummaryAt', () {
    test('later this week', () {
      // Wednesday 21 October 2026.
      expect(
        nextWeeklySummaryAt(DateTime(2026, 10, 21, 10)),
        DateTime(2026, 10, 25, 19),
      );
    });

    test('Sunday before 19:00 is today, after is next week', () {
      expect(
        nextWeeklySummaryAt(DateTime(2026, 10, 25, 18, 59)),
        DateTime(2026, 10, 25, 19),
      );
      expect(
        nextWeeklySummaryAt(DateTime(2026, 10, 25, 19)),
        DateTime(2026, 11, 1, 19),
      );
    });
  });

  group('buildWeeklySummary', () {
    final now = DateTime(2026, 10, 25, 19);

    test('nothing to say without budgets', () {
      expect(buildWeeklySummary(const [], en), isNull);
    });

    test('most at-risk budgets first, with counts', () {
      final summary = buildWeeklySummary([
        progress(budget('Rent', 1000, BudgetPeriod.monthly), [], now),
        progress(budget('Food', 100, BudgetPeriod.monthly), [
          expense(DateTime(2026, 10, 5), 120),
        ], now),
        progress(budget('Coffee', 20, BudgetPeriod.weekly), [
          expense(DateTime(2026, 10, 22), 17),
        ], now),
      ], en)!;

      expect(summary.title, 'Weekly recap: 1 budget over the limit');
      expect(summary.body.split('\n'), [
        '1 on track · 1 near limit · 1 over budget',
        'Food: \$ 120.00 of \$ 100.00 (120%)',
        'Coffee: \$ 17.00 of \$ 20.00 (85%)',
        'Rent: \$ 0.00 of \$ 1,000.00 (0%)',
      ]);
    });

    test('all on track, and "+N more" past the line limit', () {
      final summary = buildWeeklySummary([
        for (var i = 0; i < 6; i++)
          progress(budget('B$i', 100, BudgetPeriod.monthly), [], now),
      ], en)!;

      expect(summary.title, 'Weekly recap: all budgets on track');
      expect(summary.body.split('\n').last, '+2 more');
    });
  });

  group('WeeklySummaryScheduler', () {
    // Wednesday 21 October 2026.
    final now = DateTime(2026, 10, 21, 10);
    late List<(int, DateTime, String)> scheduled;
    late List<int> cancelled;

    WeeklySummaryScheduler scheduler({
      List<Budget> budgets = const [],
      List<Transaction> transactions = const [],
      bool enabled = true,
    }) {
      scheduled = [];
      cancelled = [];
      return WeeklySummaryScheduler(
        budgets: () => budgets,
        transactions: () => transactions,
        rates: () => const {},
        enabled: () => enabled,
        l10n: () => en,
        schedule: (id, at, summary) async =>
            scheduled.add((id, at, summary.body)),
        cancel: (id) async => cancelled.add(id),
        clock: () => now,
      );
    }

    test('schedules the next 4 Sundays, each computed for its date', () async {
      // A weekly budget: this week's spending counts only in the first recap.
      await scheduler(
        budgets: [budget('Coffee', 20, BudgetPeriod.weekly)],
        transactions: [expense(DateTime(2026, 10, 20), 10)],
      ).reschedule();

      expect(cancelled, WeeklySummaryScheduler.ids);
      expect(scheduled.map((s) => s.$2), [
        DateTime(2026, 10, 25, 19),
        DateTime(2026, 11, 1, 19),
        DateTime(2026, 11, 8, 19),
        DateTime(2026, 11, 15, 19),
      ]);
      expect(scheduled.first.$3, contains('Coffee: \$ 10.00 of \$ 20.00'));
      expect(scheduled[1].$3, contains('Coffee: \$ 0.00 of \$ 20.00'));
      expect(scheduled.map((s) => s.$1), WeeklySummaryScheduler.ids);
    });

    test('disabled or without budgets: only cancels', () async {
      await scheduler(
        budgets: [budget('Food', 100, BudgetPeriod.monthly)],
        enabled: false,
      ).reschedule();
      expect(scheduled, isEmpty);
      expect(cancelled, hasLength(4));

      await scheduler().reschedule();
      expect(scheduled, isEmpty);
    });

    test('a burst of changes reschedules once', () async {
      final s = scheduler(budgets: [budget('Food', 100, BudgetPeriod.monthly)]);
      final changes = StreamController<void>();
      final subscription = s.start(changes.stream);
      await Future<void>.delayed(Duration.zero);
      expect(scheduled, hasLength(4)); // initial run

      for (var i = 0; i < 5; i++) {
        changes.add(null);
      }
      // Debounced by 500 ms.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(scheduled, hasLength(8)); // one more run, not five

      await subscription.cancel();
      await changes.close();
    });
  });

  group('settings', () {
    late Directory dir;
    late Box<bool> flags;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('settings_test');
      Hive.init(dir.path);
      flags = await Hive.openBox<bool>('flags');
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await dir.delete(recursive: true);
    });

    test('both on by default, and persisted', () async {
      // A new container reads the settings again, like an app restart.
      ProviderContainer open() {
        final container = ProviderContainer(
          overrides: [
            notificationSettingsRepositoryProvider.overrideWithValue(
              NotificationSettingsRepository(flags),
            ),
          ],
        );
        addTearDown(container.dispose);
        return container;
      }

      final container = open();
      expect(container.read(notificationSettingsProvider).budgetAlerts, isTrue);
      expect(
        container.read(notificationSettingsProvider).weeklySummary,
        isTrue,
      );

      final controller = container.read(notificationSettingsProvider.notifier);
      await controller.setBudgetAlerts(false);
      await controller.setWeeklySummary(false);

      final reloaded = open().read(notificationSettingsProvider);
      expect(reloaded.budgetAlerts, isFalse);
      expect(reloaded.weeklySummary, isFalse);
    });

    test('turned-off budget alerts notify nothing', () async {
      var notified = 0;
      final service = BudgetAlertService(
        budgets: () => [budget('Food', 100, BudgetPeriod.monthly)],
        rates: () => const {},
        notify: (_) async => notified++,
        enabled: () => false,
        clock: () => DateTime(2026, 10, 21),
      );

      await service.check(
        before: const [],
        after: [expense(DateTime(2026, 10, 10), 500)],
      );
      expect(notified, 0);
    });
  });
}
