import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// A deposit (green, arrow down) or a withdrawal (red, arrow up): what,
/// when, how much.
class GoalMoveRow extends StatelessWidget {
  const GoalMoveRow({
    super.key,
    required this.deposit,
    required this.title,
    required this.date,
    required this.amount,
  });

  final bool deposit;
  final String title;
  final String date;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final color = deposit ? context.palette.income : context.palette.expense;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: context.palette.tint(color, Tint.soft),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              deposit ? Iconsax.arrow_down : Iconsax.arrow_up_3,
              size: 18,
              color: color,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.itemTitleSmall,
                ),
                Text(date, style: context.textStyles.itemMuted),
              ],
            ),
          ),
          Text(
            amount,
            style: context.textStyles.itemAmountSmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
