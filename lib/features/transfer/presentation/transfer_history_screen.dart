import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/empty_screen_widget.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/features/transfer/data/transfer_repository.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/features/transfer/presentation/widgets/history_summary_card.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class TransferHistoryScreen extends ConsumerWidget {
  const TransferHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final transferList = ref.watch(transferListProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.transfersTitle,
          style: theme.textTheme.headlineSmall,
        ),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.filter, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: transferList.when(
        data: (transfers) {
          if (transfers.isEmpty) {
            return EmptyScreenWidget(
              title: context.l10n.noTransfersYet,
              subTitle: context.l10n.noTransfersSubtitle,
              icon: Iconsax.arrow_swap_horizontal,
            );
          }

          final grouped = _groupByDate(transfers, context.l10n);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final entry = grouped.entries.elementAt(index);
                    return HistorySummaryCard(
                      label: entry.key,
                      transfers: entry.value,
                    );
                  }, childCount: grouped.length),
                ),
              ),
            ],
          );
        },
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Iconsax.warning_2, size: 40, color: theme.colorScheme.error),
              const SizedBox(height: 12),
              Text(
                errorMessage(e, context.l10n),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        loading: () => const SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: SkeletonList(count: 8),
        ),
      ),
    );
  }

  Map<String, List<Transfer>> _groupByDate(
    List<Transfer> transfers,
    AppLocalizations l10n,
  ) {
    final sorted = [...transfers]..sort((a, b) => b.date.compareTo(a.date));
    final map = <String, List<Transfer>>{};
    for (final t in sorted) {
      map.putIfAbsent(_dateLabel(t.date, l10n), () => []).add(t);
    }
    return map;
  }

  String _dateLabel(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Built from day numbers: subtracting 24 h misses on a DST change day.
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return l10n.today;
    if (d == yesterday) return l10n.yesterday;
    return DateFormat.yMMMMd().format(date);
  }
}
