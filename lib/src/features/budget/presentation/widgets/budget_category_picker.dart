import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';

/// "All expenses" as a card, or a hand-picked set of expense categories as
/// small tiles (three per row).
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

  static const _spacing = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categories = (ref.watch(categoriesListProvider).value ?? const [])
        .where((c) => c.categoryType == TransactionType.expense)
        .toList();
    final muted = theme.textTheme.labelLarge!.copyWith(
      color: context.palette.textSubtle,
      fontWeight: FontWeight.normal,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AllExpensesCard(selected: selectedIds.isEmpty, onTap: onSelectAll),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: Text(l10n.budgetOrPickCategories, style: muted)),
            if (selectedIds.isNotEmpty)
              Text(
                l10n.selectedCount(selectedIds.length),
                style: muted.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        // A grid rather than a Wrap of computed widths: three equal columns,
        // flush with both edges of the form.
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: _spacing,
          crossAxisSpacing: _spacing,
          // Taller with a large text setting, so the name keeps its room.
          childAspectRatio:
              1.4 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
          children: [
            for (final category in categories)
              _CategoryTile(
                category: category,
                selected: selectedIds.contains(category.id),
                onTap: () => onToggle(category.id),
              ),
          ],
        ),
      ],
    );
  }
}

/// A round tick in the corner of a chosen card or tile.
class _Tick extends StatelessWidget {
  const _Tick({required this.visible, required this.color, this.size = 20});

  final bool visible;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: visible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: Icon(Iconsax.tick_circle5, size: size, color: color),
    );
  }
}

class _AllExpensesCard extends StatelessWidget {
  const _AllExpensesCard({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Semantics(
      button: true,
      selected: selected,
      child: PressableScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.palette
                  .tint(primary, Tint.chip)
                  .withValues(alpha: selected ? null : 0),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? primary : (context.palette.outlineIdle),
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Row(
              spacing: 14,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: selected ? primary : primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Iconsax.wallet_3,
                    size: 22,
                    color: selected ? context.palette.onAccent : primary,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        l10n.allExpenses,
                        style: theme.textTheme.titleSmall!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? primary : null,
                        ),
                      ),
                      Text(
                        l10n.allExpensesHint,
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: context.palette.textSubtle,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                _Tick(visible: selected, color: primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.iconColor.readable(context);

    return Semantics(
      button: true,
      selected: selected,
      child: PressableScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: context.palette
                  .tint(color, Tint.pick)
                  .withValues(alpha: selected ? null : 0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? color : (context.palette.outlineIdle),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Room on the sides for the name; the tick has its corner.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          category.iconName,
                          height: 18,
                          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                        ),
                      ),
                      // The same size for every name; a name too long for
                      // the tile ends with "…" rather than shrinking.
                      Text(
                        category.displayTitle(context.l10n),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        // Same weight when chosen: bold made the name wider,
                        // and cut it, the moment it was ticked.
                        style: context.textStyles.chipCaption.copyWith(
                          color: selected ? color : null,
                        ),
                      ),
                    ],
                  ),
                ),
                // In the tile's corner, the same inset from both edges.
                Positioned(
                  top: 7,
                  right: 7,
                  child: _Tick(visible: selected, color: color, size: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
