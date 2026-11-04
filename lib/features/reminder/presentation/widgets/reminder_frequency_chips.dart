import 'package:expense_tracker/l10n/enum_labels.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';

enum FrequencyOptions { once, daily, weekly, monthly }

class ReminderFrequencyChips extends StatelessWidget {
  const ReminderFrequencyChips({
    super.key,
    required this.selectedOption,
    required this.onChanged,
  });

  final FrequencyOptions selectedOption;
  final ValueChanged<FrequencyOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    // Chips as wide as their label (see BudgetPeriodChips).
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in FrequencyOptions.values)
          ChoiceChip(
            label: Text(option.label(context.l10n)),
            selected: option == selectedOption,
            onSelected: (_) => onChanged(option),
          ),
      ],
    );
  }
}
