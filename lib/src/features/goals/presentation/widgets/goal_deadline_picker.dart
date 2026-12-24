import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/common_widgets/segmented_pill.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// None | 3 months | 6 months | 1 year | 2 years in a pill, like the budget
/// period; under it the date (tap to pick another one) and [monthlyHint].
class GoalDeadlinePicker extends StatelessWidget {
  const GoalDeadlinePicker({
    super.key,
    required this.deadline,
    required this.onChanged,
    required this.onPickDate,
    this.monthlyHint,
  });

  final DateTime? deadline;
  final ValueChanged<DateTime?> onChanged;

  /// Opens the calendar.
  final VoidCallback onPickDate;
  final String? monthlyHint;

  /// Months from today; 0 is "no deadline".
  static const options = [0, 3, 6, 12, 24];

  /// [months] months from today, on the same day (or the month's last day:
  /// 31 Jan + 1 month is 28/29 Feb, not 3 Mar).
  static DateTime inMonths(int months, DateTime now) {
    final month = DateTime(now.year, now.month + months);
    final lastDay = DateUtils.getDaysInMonth(month.year, month.month);
    return DateTime(month.year, month.month, now.day.clamp(1, lastDay));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = deadline;

    // The option matching the date; none for a date picked in the calendar.
    int? selected = date == null ? 0 : null;
    if (date != null) {
      for (final months in options.skip(1)) {
        if (DateUtils.isSameDay(inMonths(months, today), date)) {
          selected = months;
        }
      }
    }
    final muted = theme.textTheme.labelLarge!.copyWith(
      color: context.palette.textSubtle,
      fontWeight: FontWeight.normal,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SegmentedPill(
          values: options,
          selected: selected,
          label: (months) => switch (months) {
            0 => l10n.deadlineNone,
            < 12 => l10n.periodMonths(months),
            _ => l10n.yearsCount(months ~/ 12),
          },
          onChanged: (months) =>
              onChanged(months == 0 ? null : inMonths(months, today)),
        ),
        // Same line as the budget's "current period"; here it also opens
        // the calendar, for any other date.
        InkWell(
          onTap: onPickDate,
          borderRadius: BorderRadius.circular(8),
          child: Row(
            spacing: 6,
            children: [
              Icon(
                Iconsax.calendar_1,
                size: 16,
                color: context.palette.textSubtle,
              ),
              Expanded(
                child: WordSafeText(
                  date == null
                      ? l10n.noDeadlineHint
                      : l10n.deadlineOn(DateFormat.yMMMd().format(date)),
                  style: muted,
                ),
              ),
              Text(
                l10n.selectDate,
                style: muted.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (monthlyHint != null)
          Row(
            spacing: 6,
            children: [
              Icon(
                Iconsax.wallet_money,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              Expanded(
                child: Text(
                  monthlyHint!,
                  style: muted.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
