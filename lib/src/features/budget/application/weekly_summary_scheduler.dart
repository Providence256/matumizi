import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'dart:async';

import 'package:matumizi/src/features/currency/data/exchange_rate_local_repository.dart';
import 'package:matumizi/src/utils/convert_currency_helper.dart';
import 'package:matumizi/src/features/notifications/data/notification_utils.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/budget/domain/weekly_summary.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/settings/data/app_preferences_repository.dart';
import 'package:matumizi/src/features/settings/application/notification_settings_controller.dart';
import 'package:matumizi/src/features/settings/data/notification_settings_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Keeps the next Sunday recaps scheduled with up-to-date figures.
///
/// A scheduled notification's text is fixed when it is scheduled and the app
/// doesn't run in the background, so each recap is computed *for its send
/// time* and rescheduled whenever transactions or budgets change. Spending
/// only changes through the app, so the text is right when it shows.
class WeeklySummaryScheduler {
  WeeklySummaryScheduler({
    required List<Budget> Function() budgets,
    required List<Transaction> Function() transactions,
    required Map<String, double> Function() rates,
    required bool Function() enabled,
    required AppLocalizations Function() l10n,
    required Future<void> Function(int id, DateTime at, WeeklySummary summary)
    schedule,
    required Future<void> Function(int id) cancel,
    DateTime Function()? clock,
    ErrorLogger logger = const ErrorLogger(),
  }) : _logger = logger,
       _budgets = budgets,
       _transactions = transactions,
       _rates = rates,
       _enabled = enabled,
       _l10n = l10n,
       _schedule = schedule,
       _cancel = cancel,
       _clock = clock ?? DateTime.now;

  final ErrorLogger _logger;

  /// Recaps scheduled in advance, so a month without opening the app still
  /// gets them.
  static const weeksAhead = 4;

  static final ids = [
    for (var i = 0; i < weeksAhead; i++)
      NotificationUtils.notificationId('weekly-summary-$i'),
  ];

  final List<Budget> Function() _budgets;
  final List<Transaction> Function() _transactions;
  final Map<String, double> Function() _rates;
  final bool Function() _enabled;
  final AppLocalizations Function() _l10n;
  final Future<void> Function(int, DateTime, WeeklySummary) _schedule;
  final Future<void> Function(int) _cancel;
  final DateTime Function() _clock;

  Future<void> reschedule() async {
    try {
      for (final id in ids) {
        await _cancel(id);
      }
      if (!_enabled()) return;

      final budgets = _budgets();
      if (budgets.isEmpty) return;
      final transactions = _transactions();
      final rates = _rates();
      final l10n = _l10n();

      var at = nextWeeklySummaryAt(_clock());
      for (final id in ids) {
        final summary = buildWeeklySummary([
          for (final budget in budgets)
            BudgetProgress.compute(
              budget: budget,
              transactions: transactions,
              now: at,
              toBudgetCurrency: (t) => CurrencyConverter.convert(
                amount: t.amountInAccountCurr,
                rates: rates,
                from: t.accountCurrency.code,
                to: budget.currency.code,
              ),
            ),
        ], l10n);
        if (summary != null) await _schedule(id, at, summary);
        at = DateTime(at.year, at.month, at.day + 7, at.hour);
      }
    } catch (e, st) {
      _logger.logError(e, st, message: 'Weekly summary scheduling failed');
    }
  }

  /// Reschedules now, then after every burst of [changes].
  StreamSubscription<void> start(Stream<void> changes) {
    unawaited(reschedule());
    Timer? debounce;
    return changes.listen((_) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 500), reschedule);
    });
  }
}

/// Kept alive from main(); starts listening to the data it depends on, and
/// is rebuilt for each signed-in user. Null when signed out.
final weeklySummarySchedulerProvider = Provider<WeeklySummaryScheduler?>((ref) {
  if (ref.watch(sessionProvider) == null) return null;
  final budgets = ref.watch(budgetRepositoryProvider);
  final transactions = ref.watch(transactionRepositoryProvider);
  final rates = ref.watch(exchangeRateLocalRepositoryProvider);
  final notifications = ref.watch(notificationServiceProvider);

  final scheduler = WeeklySummaryScheduler(
    logger: ref.watch(errorLoggerProvider),
    budgets: budgets.getAll,
    transactions: transactions.getAll,
    rates: () => rates.getCachedRates()?.rates ?? const {},
    enabled: () => ref.read(notificationSettingsProvider).weeklySummary,
    l10n: () => ref.read(appLocalizationsProvider),
    schedule: notifications.scheduleWeeklySummary,
    cancel: notifications.cancel,
  );

  final changes = StreamController<void>();
  final subscriptions = [
    userBox<Transaction>(ref, HiveDataStore.transactionBoxName).watch(),
    userBox<Budget>(ref, HiveDataStore.budgetBoxName).watch(),
    userBox<bool>(
      ref,
      HiveDataStore.flagBoxName,
    ).watch(key: NotificationSettingsRepository.weeklySummaryKey),
    // The recap's text follows the chosen language.
    Hive.box<String>(
      HiveDataStore.preferencesBoxName,
    ).watch(key: AppPreferencesRepository.localeKey),
  ].map((stream) => stream.listen((_) => changes.add(null))).toList();
  final started = scheduler.start(changes.stream);

  ref.onDispose(() {
    for (final subscription in subscriptions) {
      subscription.cancel();
    }
    started.cancel();
    changes.close();
  });
  return scheduler;
});
