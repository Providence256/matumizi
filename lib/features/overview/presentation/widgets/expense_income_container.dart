import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/icon_container.dart';
import 'package:flutter/material.dart';

class ExpenseIncomeContainer extends StatelessWidget {
  const ExpenseIncomeContainer({
    super.key,
    required this.text,
    required this.icon,
    required this.amount,
    required this.bgColor,
    this.footer,
    this.value,
    this.format,
  });

  /// When given, the amount rolls to [value] (written with [format]).
  final double? value;
  final String Function(double value)? format;

  final String text;
  final IconData icon;
  final String amount;
  final Color bgColor;

  /// Under the amount, e.g. the comparison with the previous month.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 5,
        children: [
          Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.titleSmall!.copyWith(color: Colors.grey),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 5,
            children: [
              IconContainer(
                width: 18,
                height: 18,
                iconSize: 12,
                icon: icon,
                bgColor: bgColor,
              ),
              // Large amounts shrink instead of overflowing the card.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: value != null && format != null
                      ? AnimatedAmount(
                          value: value!,
                          format: format!,
                          style: Theme.of(context).textTheme.titleMedium,
                        )
                      : Text(
                          amount,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                ),
              ),
            ],
          ),
          ?footer,
        ],
      ),
    );
  }
}
