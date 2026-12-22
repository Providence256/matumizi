import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/lock/domain/pin.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/transaction/domain/transaction_filter.dart';
import 'package:matumizi/src/localization/app_localizations.dart';

/// Display names of domain enums, in the user's language.
extension BudgetPeriodLabels on BudgetPeriod {
  /// "Monthly": the period chips of the budget form.
  String label(AppLocalizations l10n) => switch (this) {
    BudgetPeriod.daily => l10n.periodDaily,
    BudgetPeriod.weekly => l10n.periodWeekly,
    BudgetPeriod.monthly => l10n.periodMonthly,
    BudgetPeriod.yearly => l10n.periodYearly,
  };

  /// "This month": the running period, on a budget card.
  String currentLabel(AppLocalizations l10n) => switch (this) {
    BudgetPeriod.daily => l10n.periodCurrentDay,
    BudgetPeriod.weekly => l10n.periodCurrentWeek,
    BudgetPeriod.monthly => l10n.periodCurrentMonth,
    BudgetPeriod.yearly => l10n.periodCurrentYear,
  };

  /// "this month": inside a sentence ("You have used 85% this month").
  String inSentence(AppLocalizations l10n) => switch (this) {
    BudgetPeriod.daily => l10n.periodInDay,
    BudgetPeriod.weekly => l10n.periodInWeek,
    BudgetPeriod.monthly => l10n.periodInMonth,
    BudgetPeriod.yearly => l10n.periodInYear,
  };
}

extension LockDelayLabels on LockDelay {
  String label(AppLocalizations l10n) => switch (this) {
    LockDelay.immediately => l10n.lockImmediately,
    LockDelay.oneMinute => l10n.lockAfterOneMinute,
    LockDelay.fiveMinutes => l10n.lockAfterFiveMinutes,
  };
}

extension FilterPeriodLabels on FilterPeriod {
  String label(AppLocalizations l10n) => switch (this) {
    FilterPeriod.all => l10n.periodAllTime,
    FilterPeriod.thisMonth => l10n.periodThisMonth,
    FilterPeriod.lastMonth => l10n.periodLastMonth,
    FilterPeriod.last3Months => l10n.periodLast3Months,
    FilterPeriod.thisYear => l10n.periodThisYear,
    FilterPeriod.custom => l10n.periodCustom,
  };
}

extension FrequencyLabels on FrequencyOptions {
  String label(AppLocalizations l10n) => switch (this) {
    FrequencyOptions.once => l10n.frequencyOnce,
    FrequencyOptions.daily => l10n.frequencyDaily,
    FrequencyOptions.weekly => l10n.frequencyWeekly,
    FrequencyOptions.monthly => l10n.frequencyMonthly,
  };
}

extension RecurrenceLabels on RecurrenceFrequency {
  /// "Monthly": the repeat chips.
  String label(AppLocalizations l10n) => switch (this) {
    RecurrenceFrequency.daily => l10n.frequencyDaily,
    RecurrenceFrequency.weekly => l10n.frequencyWeekly,
    RecurrenceFrequency.monthly => l10n.frequencyMonthly,
    RecurrenceFrequency.yearly => l10n.frequencyYearly,
  };

  /// "Month": the repeat pill of a new transaction.
  String shortLabel(AppLocalizations l10n) => switch (this) {
    RecurrenceFrequency.daily => l10n.periodDaily,
    RecurrenceFrequency.weekly => l10n.periodWeekly,
    RecurrenceFrequency.monthly => l10n.periodMonthly,
    RecurrenceFrequency.yearly => l10n.periodYearly,
  };

  /// "Every 2 months".
  String every(AppLocalizations l10n, int interval) => switch (this) {
    RecurrenceFrequency.daily => l10n.everyDays(interval),
    RecurrenceFrequency.weekly => l10n.everyWeeks(interval),
    RecurrenceFrequency.monthly => l10n.everyMonths(interval),
    RecurrenceFrequency.yearly => l10n.everyYears(interval),
  };
}
