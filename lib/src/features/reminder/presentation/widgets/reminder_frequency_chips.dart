import 'package:matumizi/src/common_widgets/animated_choice_chip.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:flutter/material.dart';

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
    // Chips as wide as their label, wrapping to a second line if needed:
    // equal slots squeezed the longer French labels.
    return AnimatedChoiceChips(
      children: [
        for (final option in FrequencyOptions.values)
          AnimatedChoiceChip(
            label: option.label(context.l10n),
            selected: option == selectedOption,
            onTap: () => onChanged(option),
          ),
      ],
    );
  }
}
