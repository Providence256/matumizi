import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/transaction/domain/transaction_filter.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_filter_sheet.dart';

// ── Filters ─────────────────────────────────────────────────────────────────

class FilterBar extends ConsumerWidget {
  const FilterBar({
    super.key,
    required this.filter,
    required this.onChanged,
    required this.onClear,
  });

  final TransactionFilter filter;
  final void Function(TransactionFilter Function(TransactionFilter)) onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesListProvider).value ?? const [];

    final l10n = context.l10n;
    String countLabel(String name, int count) =>
        count == 0 ? name : '$name ($count)';

    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          // First, so it's in sight as soon as a filter is on.
          if (filter.activeCount > 0)
            FilterChipButton(
              icon: Iconsax.close_circle,
              label: l10n.clearAll,
              active: false,
              showArrow: false,
              onTap: onClear,
            ),
          FilterChipButton(
            icon: Iconsax.arrow_swap_horizontal,
            label: switch (filter.type) {
              null => l10n.filterAllTypes,
              TransactionType.expense => l10n.expenses,
              TransactionType.income => l10n.income,
            },
            active: filter.type != null,
            onTap: () async {
              final picked = await pickOneInSheet<TransactionType?>(
                context,
                title: l10n.filterType,
                options: [
                  (null, l10n.filterAllTypes),
                  (TransactionType.expense, l10n.expenses),
                  (TransactionType.income, l10n.income),
                ],
                selected: filter.type,
              );
              if (picked != null) {
                onChanged((f) => f.copyWith(type: () => picked.$1));
              }
            },
          ),
          FilterChipButton(
            icon: Iconsax.calendar_1,
            label: _periodLabel(filter, l10n),
            active: filter.period != FilterPeriod.all,
            onTap: () async {
              final picked = await pickOneInSheet<FilterPeriod>(
                context,
                title: l10n.filterPeriod,
                options: [
                  for (final p in FilterPeriod.values)
                    (
                      p,
                      p == FilterPeriod.custom
                          ? l10n.periodCustomOption
                          : p.label(l10n),
                    ),
                ],
                selected: filter.period,
              );
              if (picked == null || !context.mounted) return;

              final period = picked.$1;
              if (period != FilterPeriod.custom) {
                onChanged((f) => f.copyWith(period: period));
                return;
              }

              final now = clock.now();
              final current = filter.customRange;
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime(now.year + 1, 12, 31),
                // The stored end is exclusive; the picker shows the last day.
                initialDateRange: current == null
                    ? null
                    : DateTimeRange(
                        start: current.start,
                        end: current.end.subtract(const Duration(days: 1)),
                      ),
              );
              if (range == null) return;
              onChanged(
                (f) => f.copyWith(
                  period: FilterPeriod.custom,
                  customRange: TransactionFilter.daysRange(
                    range.start,
                    range.end,
                  ),
                ),
              );
            },
          ),
          FilterChipButton(
            icon: Iconsax.wallet_3,
            label: countLabel(l10n.accountsTitle, filter.accountIds.length),
            active: filter.accountIds.isNotEmpty,
            onTap: () async {
              final picked = await pickManyInSheet(
                context,
                title: l10n.accountsTitle,
                options: [
                  for (final a in accounts)
                    FilterOption(
                      a.id,
                      a.name,
                      iconName: a.iconName,
                      color: a.iconColor.readable(context),
                    ),
                ],
                selected: filter.accountIds,
              );
              if (picked != null) {
                onChanged((f) => f.copyWith(accountIds: picked));
              }
            },
          ),
          FilterChipButton(
            icon: Iconsax.category,
            label: countLabel(l10n.categoriesTitle, filter.categoryIds.length),
            active: filter.categoryIds.isNotEmpty,
            onTap: () async {
              // Expenses first, then income, each in its own order.
              final visible = filter.type == null
                  ? [
                      ...categories.where(
                        (c) => c.categoryType == TransactionType.expense,
                      ),
                      ...categories.where(
                        (c) => c.categoryType != TransactionType.expense,
                      ),
                    ]
                  : categories.where((c) => c.categoryType == filter.type);
              final picked = await pickManyInSheet(
                context,
                title: l10n.categoriesTitle,
                options: [
                  for (final c in visible)
                    FilterOption(
                      c.id,
                      c.displayTitle(context.l10n),
                      iconName: c.iconName,
                      color: c.iconColor.readable(context),
                      // Both kinds shown: under their own titles.
                      section: filter.type != null
                          ? null
                          : c.categoryType == TransactionType.expense
                          ? l10n.expenses
                          : l10n.income,
                    ),
                ],
                selected: filter.categoryIds,
              );
              if (picked != null) {
                onChanged((f) => f.copyWith(categoryIds: picked));
              }
            },
          ),
        ],
      ),
    );
  }
}

/// "This month", or "Mar 3 – Mar 17" for a custom range.
String _periodLabel(TransactionFilter filter, AppLocalizations l10n) {
  final range = filter.customRange;
  if (filter.period != FilterPeriod.custom || range == null) {
    return filter.period.label(l10n);
  }
  final last = range.end.subtract(const Duration(days: 1));
  final format = range.start.year == last.year
      ? DateFormat.MMMd()
      : DateFormat.yMMMd();
  return '${format.format(range.start)} – ${format.format(last)}';
}

/// A filter of the bar: its icon, its value, and an arrow that opens its
/// sheet. Filled with the brand colour while it filters.
class FilterChipButton extends StatelessWidget {
  const FilterChipButton({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.showArrow = true,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = active
        ? palette.onAccent
        : Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      // A button; "selected" while it filters.
      child: Semantics(
        button: true,
        selected: active,
        child: PressableScale(
          scale: 0.95,
          child: OutlinedSurface(
            // The brand purple, not the theme's primary: white stays readable
            // on it in dark mode too (see contrast_test).
            color: active ? palette.brand : palette.card,
            radius: OutlinedSurface.pill,
            side: BorderSide(
              color: active ? palette.brand : palette.cardBorder,
            ),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: active ? foreground : palette.textMuted,
                    ),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (showArrow)
                      Icon(Iconsax.arrow_down_1, size: 14, color: foreground),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
