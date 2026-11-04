import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// "All expenses", or a hand-picked set of expense categories.
class BudgetCategoryPicker extends ConsumerWidget {
  const BudgetCategoryPicker({
    super.key,
    required this.selectedIds,
    required this.onToggle,
    required this.onSelectAll,
  });

  final List<String> selectedIds;
  final ValueChanged<String> onToggle;
  final VoidCallback onSelectAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = (ref.watch(categoriesListProvider).value ?? const [])
        .where((c) => c.categoryType == TransactionType.expense)
        .toList();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChip(
          label: Text(context.l10n.allExpenses),
          selected: selectedIds.isEmpty,
          onSelected: (_) => onSelectAll(),
        ),
        for (final category in categories)
          _CategoryChip(
            category: category,
            selected: selectedIds.contains(category.id),
            onTap: () => onToggle(category.id),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: SvgPicture.asset(
        category.iconName,
        height: 16,
        colorFilter: ColorFilter.mode(
          category.iconColor.readable(context),
          BlendMode.srcIn,
        ),
      ),
      label: Text(category.displayTitle(context.l10n)),
      selected: selected,
      showCheckmark: false,
      selectedColor: category.iconColor.withValues(alpha: 0.2),
      side: BorderSide(
        color: selected
            ? category.iconColor.readable(context)
            : Theme.of(context).colorScheme.outline,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
