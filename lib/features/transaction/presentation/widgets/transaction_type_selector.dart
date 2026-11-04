import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionTypeSelector extends ConsumerWidget {
  const TransactionTypeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final TransactionType value;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        spacing: 10,
        children: TransactionType.values.map((type) {
          final selectedType = type.name == value.name;
          return _buildOption(
            context: context,
            icon: type.name == TransactionType.expense.name
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            title:
                (type == TransactionType.expense
                        ? context.l10n.typeExpense
                        : context.l10n.typeIncome)
                    .toUpperCase(),
            selected: selectedType,
            onTap: () => onChanged(type),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required String title,
    required bool selected,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(vertical: 12),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: selected ? AppColors.secondaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? Colors.white
                    : Theme.of(context).colorScheme.primary,
              ),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
