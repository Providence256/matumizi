import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/segmented_pill.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// Day | Week | Month | Year in a pill, and the dates of the period it
/// would cover now ("Période en cours : 1 déc. – 31 déc.").
class BudgetPeriodChips extends StatelessWidget {
  const BudgetPeriodChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final BudgetPeriod selected;
  final ValueChanged<BudgetPeriod> onChanged;

  static String _range(BudgetPeriod period, DateTime now) {
    final range = period.rangeFor(now);
    // `end` is exclusive: the last day is the one before.
    final last = range.end.subtract(const Duration(days: 1));
    final format = period == BudgetPeriod.yearly
        ? DateFormat.yMMMd()
        : DateFormat.MMMd();
    if (period == BudgetPeriod.daily) return format.format(range.start);
    return '${format.format(range.start)} – ${format.format(last)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SegmentedPill(
          values: BudgetPeriod.values,
          selected: selected,
          label: (period) => period.label(l10n),
          onChanged: onChanged,
        ),
        Row(
          spacing: 6,
          children: [
            Icon(
              Iconsax.calendar_1,
              size: 16,
              color: context.palette.textSubtle,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, ?current],
                ),
                child: Text(
                  l10n.budgetCurrentPeriod(_range(selected, clock.now())),
                  key: ValueKey(selected),
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: context.palette.textSubtle,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
