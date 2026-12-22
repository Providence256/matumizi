import 'package:matumizi/src/theme/text_field_theme.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class CurrencyAmountField extends StatelessWidget {
  const CurrencyAmountField({
    super.key,
    required this.controller,
    required this.currency,
    required this.onChanged,
    this.label,
    this.initialValue,
    this.onCurrencyTap,
    this.isEnabled = false,
  });

  final TextEditingController controller;
  final String currency;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? initialValue;
  final VoidCallback? onCurrencyTap;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Row(
      spacing: 12,
      // Top: an error under the amount must not stretch the button.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: TextFormField(
            initialValue: initialValue,
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              hintText: '0.00',
              // The theme's muted hint, as big as the amount it stands for.
              hintStyle: theme.inputDecorationTheme.hintStyle?.merge(
                context.textStyles.amountInput.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            style: context.textStyles.amountInput,
            onChanged: onChanged,
          ),
        ),
        // Same height and corners as the field beside it; a share of the
        // width rather than a fixed one.
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 58,
            child: TextButton(
              onPressed: onCurrencyTap,
              style: TextButton.styleFrom(
                backgroundColor: primary.withValues(alpha: 0.10),
                foregroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(TextFieldTheme.radius),
                  side: isEnabled
                      ? BorderSide(color: theme.colorScheme.outline)
                      : BorderSide.none,
                ),
                textStyle: context.textStyles.buttonLabelSmall,
              ),
              child: Text(currency),
            ),
          ),
        ),
      ],
    );
  }
}
