import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/l10n/enum_labels.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Same look as the reminder frequency and "Repeat" chips.
class BudgetPeriodChips extends StatelessWidget {
  const BudgetPeriodChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final BudgetPeriod selected;
  final ValueChanged<BudgetPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    // Chips as wide as their label, wrapping to a second line if needed:
    // four equal slots squeezed "Semaine" (French, large text).
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final period in BudgetPeriod.values)
          ChoiceChip(
            label: Text(period.label(context.l10n)),
            selected: period == selected,
            onSelected: (_) => onChanged(period),
          ),
      ],
    );
  }
}
