import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/home/presentation/home_screen.dart';
import 'package:expense_tracker/features/transaction/domain/transaction_filter.dart';
import 'package:expense_tracker/features/transaction/presentation/all_transactions_providers.dart';
import 'package:expense_tracker/features/transaction/presentation/csv_export.dart';
import 'package:expense_tracker/l10n/enum_labels.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

class AllTransactionsScreen extends ConsumerStatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  ConsumerState<AllTransactionsScreen> createState() =>
      _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends ConsumerState<AllTransactionsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _update(TransactionFilter Function(TransactionFilter) change) {
    final notifier = ref.read(transactionFilterProvider.notifier);
    notifier.state = change(notifier.state);
  }

  Future<void> _export(BuildContext buttonContext) async {
    final l10n = context.l10n;
    final transactions = ref.read(filteredTransactionsProvider).value ?? [];
    void toast(String message, ToastificationType type) => toastification.show(
      type: type,
      style: ToastificationStyle.fillColored,
      title: Text(message),
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.bottomRight,
    );

    if (transactions.isEmpty) {
      toast(l10n.exportEmpty, ToastificationType.info);
      return;
    }
    try {
      await shareTransactionsCsv(buttonContext, ref, transactions);
    } catch (e) {
      toast(l10n.exportFailed, ToastificationType.error);
    }
  }

  void _clearAll() {
    _searchController.clear();
    ref.read(transactionFilterProvider.notifier).state =
        const TransactionFilter();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(transactionFilterProvider);
    final transactionsAsync = ref.watch(filteredTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.transactionsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          // Exports what is shown: the search and filters apply.
          Builder(
            builder: (buttonContext) => IconButton(
              tooltip: context.l10n.export,
              icon: const Icon(Iconsax.export_1),
              onPressed: () => _export(buttonContext),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: context.l10n.searchTransactionsHint,
                prefixIcon: const Icon(Iconsax.search_normal, size: 20),
                suffixIcon: filter.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.clearSearch,
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          _update((f) => f.copyWith(query: ''));
                        },
                      ),
              ),
              onChanged: (value) => _update((f) => f.copyWith(query: value)),
            ),
          ),
          _FilterBar(filter: filter, onChanged: _update, onClear: _clearAll),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) => transactions.isEmpty
                  ? _NoResults(canClear: !filter.isEmpty, onClear: _clearAll)
                  : _GroupedList(transactions: transactions),
              error: (e, st) =>
                  Center(child: Text(errorMessage(e, context.l10n))),
              loading: () => const SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: SkeletonList(count: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Filters ─────────────────────────────────────────────────────────────────

class _FilterBar extends ConsumerWidget {
  const _FilterBar({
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
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _FilterChipButton(
            label: switch (filter.type) {
              null => l10n.filterAllTypes,
              TransactionType.expense => l10n.expenses,
              TransactionType.income => l10n.income,
            },
            active: filter.type != null,
            onTap: () async {
              final picked = await _pickOne<TransactionType?>(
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
          _FilterChipButton(
            label: _periodLabel(filter, l10n),
            active: filter.period != FilterPeriod.all,
            onTap: () async {
              final picked = await _pickOne<FilterPeriod>(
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

              final now = DateTime.now();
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
          _FilterChipButton(
            label: countLabel(l10n.accountsTitle, filter.accountIds.length),
            active: filter.accountIds.isNotEmpty,
            onTap: () async {
              final picked = await _pickMany(
                context,
                title: l10n.accountsTitle,
                options: [
                  for (final a in accounts)
                    _Option(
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
          _FilterChipButton(
            label: countLabel(l10n.categoriesTitle, filter.categoryIds.length),
            active: filter.categoryIds.isNotEmpty,
            onTap: () async {
              final visible = filter.type == null
                  ? categories
                  : categories.where((c) => c.categoryType == filter.type);
              final picked = await _pickMany(
                context,
                title: l10n.categoriesTitle,
                options: [
                  for (final c in visible)
                    _Option(
                      c.id,
                      c.displayTitle(context.l10n),
                      iconName: c.iconName,
                      color: c.iconColor.readable(context),
                    ),
                ],
                selected: filter.categoryIds,
              );
              if (picked != null) {
                onChanged((f) => f.copyWith(categoryIds: picked));
              }
            },
          ),
          if (filter.activeCount > 0)
            TextButton(onPressed: onClear, child: Text(l10n.clearAll)),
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

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        onPressed: onTap,
        backgroundColor: active ? primary.withValues(alpha: 0.12) : null,
        side: BorderSide(
          color: active ? primary : Theme.of(context).colorScheme.outline,
        ),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [Text(label), const Icon(Iconsax.arrow_down_1, size: 14)],
        ),
      ),
    );
  }
}

/// Single choice in a bottom sheet. Returns a record so that choosing a
/// null value ("All types") can be told apart from dismissing the sheet.
Future<(T,)?> _pickOne<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T selected,
}) {
  return showModalBottomSheet<(T,)>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetTitle(title),
          for (final (value, label) in options)
            ListTile(
              title: Text(label),
              trailing: value == selected
                  ? Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              onTap: () => Navigator.of(context).pop((value,)),
            ),
        ],
      ),
    ),
  );
}

class _Option {
  const _Option(
    this.id,
    this.label, {
    required this.iconName,
    required this.color,
  });

  final String id;
  final String label;
  final String iconName;
  final Color color;
}

/// Multiple choice in a bottom sheet; an empty selection means "all".
Future<Set<String>?> _pickMany(
  BuildContext context, {
  required String title,
  required List<_Option> options,
  required Set<String> selected,
}) {
  final picked = {...selected};
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetTitle(title),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final option in options)
                      CheckboxListTile(
                        value: picked.contains(option.id),
                        onChanged: (checked) => setState(
                          () => checked == true
                              ? picked.add(option.id)
                              : picked.remove(option.id),
                        ),
                        secondary: SvgPicture.asset(
                          option.iconName,
                          height: 22,
                          colorFilter: ColorFilter.mode(
                            option.color,
                            BlendMode.srcIn,
                          ),
                        ),
                        title: Text(option.label),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(<String>{}),
                        child: Text(context.l10n.all),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(picked),
                        child: Text(context.l10n.apply),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}

// ── Results ─────────────────────────────────────────────────────────────────

class _GroupedList extends ConsumerWidget {
  const _GroupedList({required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = groupByDay(transactions);
    // Flattened so the list stays lazy even with thousands of rows.
    final rows = <Object>[
      for (final group in groups) ...[group.day, ...group.transactions],
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      itemCount: rows.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _Totals(count: transactions.length);
        final row = rows[index - 1];
        // The first screenful cascades in; later rows just appear.
        return FadeSlideIn(
          index: index,
          child: row is DateTime
              ? _DayHeader(day: row)
              : TransactionTile(transaction: row as Transaction),
        );
      },
    );
  }
}

class _Totals extends ConsumerWidget {
  const _Totals({required this.count});

  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(filteredTotalsProvider);
    final currency = ref.watch(defaultCurrencyProvider);
    final style = Theme.of(context).textTheme.titleSmall!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(context.l10n.transactionCount(count), style: style),
          if (totals != null) ...[
            Text(
              '+${MoneyFormat.format(totals.income, currency)}',
              style: style.copyWith(color: Colors.green),
            ),
            Text(
              '-${MoneyFormat.format(totals.expense, currency)}',
              style: style.copyWith(color: Colors.red),
            ),
            if (totals.unconverted > 0)
              Text(
                context.l10n.notConvertedCount(totals.unconverted),
                style: style.copyWith(color: Colors.orange),
              ),
          ],
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final DateTime day;

  String _label(AppLocalizations l10n) {
    final now = DateTime.now();
    // UTC calendar dates: a daylight-saving change can't shift the count.
    final difference = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    if (difference == 0) return l10n.today;
    if (difference == 1) return l10n.yesterday;
    // Locale-aware: "Tuesday, October 21" / "mardi 21 octobre".
    return day.year == now.year
        ? DateFormat.MMMMEEEEd().format(day)
        : DateFormat.yMMMMEEEEd().format(day);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(
        _label(context.l10n),
        style: Theme.of(
          context,
        ).textTheme.titleSmall!.copyWith(color: Colors.grey),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.canClear, required this.onClear});

  final bool canClear;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          const Icon(Iconsax.search_status, size: 40, color: Colors.grey),
          Text(
            canClear
                ? context.l10n.noTransactionsMatch
                : context.l10n.noTransactionsYet,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (canClear)
            TextButton(
              onPressed: onClear,
              child: Text(context.l10n.clearFilters),
            ),
        ],
      ),
    );
  }
}
