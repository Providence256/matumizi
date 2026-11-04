import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/l10n/enum_labels.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// "Repeat: Never / Daily / Weekly / Monthly / Yearly" on a new
/// transaction. Chips wrap: five don't fit a small phone's width.
class RepeatSection extends StatelessWidget {
  const RepeatSection({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// Null is "Never".
  final RecurrenceFrequency? selected;
  final ValueChanged<RecurrenceFrequency?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(l10n.repeat, style: textTheme.titleMedium),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(l10n.repeatNever),
              selected: selected == null,
              onSelected: (_) => onChanged(null),
            ),
            for (final frequency in RecurrenceFrequency.values)
              ChoiceChip(
                label: Text(frequency.label(l10n)),
                selected: selected == frequency,
                onSelected: (_) => onChanged(frequency),
              ),
          ],
        ),
        if (selected != null)
          Text(
            l10n.repeatHint,
            style: textTheme.titleSmall!.copyWith(color: Colors.grey),
          ),
      ],
    );
  }
}
