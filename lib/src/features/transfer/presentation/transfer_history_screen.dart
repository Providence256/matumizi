import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/empty_screen_widget.dart';
import 'package:matumizi/src/common_widgets/hero_card.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/transfer/data/transfer_repository.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/widgets/history_summary_card.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: FadeSlideIn(child: _TransfersSummary(transfers)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final entry = grouped.entries.elementAt(index);
                    return FadeSlideIn(
                      index: index + 1,
                      child: HistorySummaryCard(
                        label: entry.key,
                        transfers: entry.value,
                      ),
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
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    // Built from day numbers: subtracting 24 h misses on a DST change day.
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return l10n.today;
    if (d == yesterday) return l10n.yesterday;
    return DateFormat.yMMMMd().format(date);
  }
}

/// The purple card on top: transfers this month, in all, and the route
/// used most.
class _TransfersSummary extends ConsumerWidget {
  const _TransfersSummary(this.transfers);

  final List<Transfer> transfers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = clock.now();
    final thisMonth = transfers
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .length;

    // The most frequent from → to.
    final routes = <(String, String), int>{};
    for (final t in transfers) {
      routes.update(
        (t.fromAccountId, t.toAccountId),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    final top = routes.entries.reduce((a, b) => a.value >= b.value ? a : b);
    String name(String id) =>
        ref.watch(accountByIdProvider(id))?.name ?? l10n.deletedAccount;

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            spacing: 10,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: context.palette.onAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Iconsax.arrow_swap_horizontal,
                  color: context.palette.onAccent,
                  size: 20,
                ),
              ),
              Expanded(
                child: Text(
                  l10n.transfersTotal(transfers.length),
                  style: context.textStyles.heroLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.transfersThisMonth(thisMonth),
            style: context.textStyles.heroAmountSmall,
          ),
          const SizedBox(height: 6),
          // "Le plus fréquent", then the route in a pill.
          Text(
            l10n.transfersFrequentRoute,
            style: context.textStyles.heroCaption,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: context.palette.onAccent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(
                  Iconsax.routing_2,
                  size: 14,
                  color: context.palette.onAccent,
                ),
                Flexible(
                  child: Text(
                    name(top.key.$1),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.heroCaption.copyWith(
                      color: context.palette.onAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Iconsax.arrow_right_1,
                  size: 12,
                  color: context.palette.onAccent,
                ),
                Flexible(
                  child: Text(
                    name(top.key.$2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.heroCaption.copyWith(
                      color: context.palette.onAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
