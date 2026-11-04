import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/budget/domain/budget_progress.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';

/// When the weekly recap is sent: Sundays at 19:00, local time.
const weeklySummaryWeekday = DateTime.sunday;
const weeklySummaryHour = 19;

/// The next send time strictly after [now].
DateTime nextWeeklySummaryAt(DateTime now) {
  final daysAhead = (weeklySummaryWeekday - now.weekday) % 7;
  var candidate = DateTime(
    now.year,
    now.month,
    now.day + daysAhead,
    weeklySummaryHour,
  );
  if (!candidate.isAfter(now)) {
    candidate = DateTime(
      candidate.year,
      candidate.month,
      candidate.day + 7,
      weeklySummaryHour,
    );
  }
  return candidate;
}

class WeeklySummary {
  const WeeklySummary(this.title, this.body);

  final String title;
  final String body;
}

/// Recap of [progressList], computed for the moment it will be shown.
/// Null when there are no budgets: nothing to tell.
WeeklySummary? buildWeeklySummary(
  List<BudgetProgress> progressList,
  AppLocalizations l10n, {
  int maxLines = 4,
}) {
  if (progressList.isEmpty) return null;

  int count(BudgetStatus status) =>
      progressList.where((p) => p.status == status).length;
  final over = count(BudgetStatus.exceeded);
  final near = count(BudgetStatus.warning);
  final onTrack = count(BudgetStatus.onTrack);

  final title = over > 0
      ? l10n.weeklyRecapOver(over)
      : near > 0
      ? l10n.weeklyRecapNear(near)
      : l10n.weeklyRecapAllOnTrack;

  // Most at-risk first.
  final sorted = [...progressList]..sort((a, b) => b.ratio.compareTo(a.ratio));
  final lines = [
    [
      if (onTrack > 0) l10n.countOnTrack(onTrack),
      if (near > 0) l10n.countNearLimit(near),
      if (over > 0) l10n.countOverBudget(over),
    ].join(' · '),
    for (final p in sorted.take(maxLines))
      l10n.weeklyRecapLine(
        p.budget.name,
        MoneyFormat.format(p.spent, p.budget.currency),
        MoneyFormat.format(p.budget.amount, p.budget.currency),
        (p.ratio * 100).round(),
      ),
    if (sorted.length > maxLines) l10n.moreCount(sorted.length - maxLines),
  ];

  return WeeklySummary(title, lines.join('\n'));
}
