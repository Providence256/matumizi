import 'package:clock/clock.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/overview_providers.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/chart_filter_sheet.dart';

/// "décembre 2026" (or "oct. – déc. 2026"), arrows to move by a whole
/// period, and the filter button (period, chart style).
class PeriodSelector extends ConsumerWidget {
  const PeriodSelector({
    super.key,
    required this.lastMonth,
    required this.period,
  });

  final DateTime lastMonth;
  final OverviewPeriod period;

  static String label(DateTime lastMonth, OverviewPeriod period) {
    if (period.months == 1) return DateFormat.yMMMM().format(lastMonth);
    final first = DateTime(lastMonth.year, lastMonth.month - period.months + 1);
    final start = first.year == lastMonth.year
        ? DateFormat.MMM().format(first)
        : DateFormat.yMMM().format(first);
    return '$start – ${DateFormat.yMMM().format(lastMonth)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = clock.now();
    final isCurrent =
        lastMonth.year == now.year && lastMonth.month == now.month;

    void shift(int direction) {
      ref
          .read(selectedMonthProvider.notifier)
          .select(
            DateTime(
              lastMonth.year,
              lastMonth.month + direction * period.months,
            ),
          );
    }

    return Row(
      children: [
        IconButton(
          tooltip: context.l10n.previousPeriod,
          onPressed: () => shift(-1),
          icon: const Icon(Iconsax.arrow_left_2),
        ),
        Expanded(
          child: Text(
            label(lastMonth, period),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton(
          tooltip: context.l10n.nextPeriod,
          // No future months: there is nothing to show yet.
          onPressed: isCurrent ? null : () => shift(1),
          icon: const Icon(Iconsax.arrow_right_3),
        ),
        IconButton.filledTonal(
          tooltip: context.l10n.overviewFilterCharts,
          // Brand purple, like the sheet it opens (the theme's tonal
          // colour is orange).
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.12),
            foregroundColor: Theme.of(context).colorScheme.primary,
          ),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            // In front of the bottom navigation bar, not inside the tab.
            useRootNavigator: true,
            showDragHandle: true,
            // Its own height, scrolling on a short screen.
            isScrollControlled: true,
            builder: (_) => const ChartFilterSheet(),
          ),
          icon: const Icon(Iconsax.setting_4),
        ),
      ],
    );
  }
}
