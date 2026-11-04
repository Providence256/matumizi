import 'package:flutter/material.dart';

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
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: TextFormField(
            initialValue: initialValue,
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              hintText: '0.00',
              hintStyle: TextStyle(fontSize: 18),
              errorStyle: TextStyle(fontSize: 12),
            ),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 90,
          child: TextButton(
            onPressed: onCurrencyTap,
            style: TextButton.styleFrom(
              fixedSize: Size(90, 45),
              side: BorderSide(
                color: isEnabled
                    ? Theme.of(context).colorScheme.outline
                    : Theme.of(context).colorScheme.primary,
              ),
              textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            child: Text(currency),
          ),
        ),
      ],
    );
  }
}
