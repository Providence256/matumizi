import 'package:matumizi/src/routing/app_layout.dart';
import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/common_widgets/title_widget.dart';
import 'package:matumizi/src/features/home/presentation/widgets/empty_container.dart';
import 'package:matumizi/src/features/home/presentation/widgets/home_dashboard.dart';
import 'package:matumizi/src/features/home/presentation/widgets/home_header.dart';
import 'package:matumizi/src/features/home/presentation/widgets/balance_hero.dart';
import 'package:matumizi/src/features/home/presentation/widgets/quick_actions.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/home/presentation/widgets/transaction_list.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// The latest transactions of the current month shown on Home; the full,
  /// searchable list is behind "See all".
  static const _recentCount = 5;

  static List<Transaction> _recentOfThisMonth(List<Transaction> all) {
    final now = clock.now();
    return all
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .take(_recentCount)
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionList = ref.watch(transactionListProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          // Bottom padding keeps the last row above the centre button.
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FadeSlideIn(child: HomeHeader()),
              const SizedBox(height: 14),
              const FadeSlideIn(index: 1, child: BalanceHero()),
              const SizedBox(height: 16),
              const FadeSlideIn(index: 2, child: QuickActions()),
              const SizedBox(height: 16),
              const FadeSlideIn(index: 3, child: BudgetAndGoalCards()),
              const SizedBox(height: 18),
              TitleWidget(
                title: context.l10n.transactionsTitle,
                showSeeAllButton: true,
                onSeeAll: () =>
                    context.openDetail(AppRoute.allTransactions.name),
              ),
              const SizedBox(height: 8),
              transactionList.when(
                data: (transactions) {
                  final recent = _recentOfThisMonth(transactions);
                  return recent.isEmpty
                      ? const EmptyContainer()
                      : TransactionList(transactions: recent);
                },
                error: (e, st) =>
                    Center(child: Text(errorMessage(e, context.l10n))),
                loading: () => const SkeletonList(count: 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
