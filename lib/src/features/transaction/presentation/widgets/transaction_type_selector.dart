import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// Expense | Income in a pill: a thumb in the type's colour (orange for an
/// expense, green for an income) slides under the chosen one.
class TransactionTypeSelector extends ConsumerWidget {
  const TransactionTypeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final TransactionType value;
  final ValueChanged<TransactionType> onChanged;

  static const _duration = Duration(milliseconds: 300);

  static Color colorOf(BuildContext context, TransactionType type) =>
      type == TransactionType.expense
      ? context.palette.accent
      : context.palette.success;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final expense = value == TransactionType.expense;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.palette.control,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: _duration,
              curve: Curves.easeOutCubic,
              alignment: expense ? Alignment.centerLeft : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: AnimatedContainer(
                  duration: _duration,
                  decoration: BoxDecoration(
                    color: colorOf(context, value),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final type in TransactionType.values)
                Expanded(
                  // Read as "Expense, selected, 1 of 2" style choices.
                  child: Semantics(
                    button: true,
                    inMutuallyExclusiveGroup: true,
                    selected: type == value,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(type),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 6,
                          children: [
                            Icon(
                              type == TransactionType.expense
                                  ? Iconsax.arrow_up_3
                                  : Iconsax.arrow_down,
                              size: 16,
                              color: type == value
                                  ? context.palette.onAccent
                                  : colorOf(context, type),
                            ),
                            Flexible(
                              child: AnimatedDefaultTextStyle(
                                duration: _duration,
                                style: context.textStyles.segmentLabel.copyWith(
                                  color: type == value
                                      ? context.palette.onAccent
                                      : theme.colorScheme.onSurface.withValues(
                                          alpha: 0.6,
                                        ),
                                ),
                                child: Text(
                                  type == TransactionType.expense
                                      ? context.l10n.typeExpense
                                      : context.l10n.typeIncome,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
