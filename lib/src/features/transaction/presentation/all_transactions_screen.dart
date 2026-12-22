import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/transaction/domain/transaction_filter.dart';
import 'package:matumizi/src/features/transaction/presentation/all_transactions_providers.dart';
import 'package:matumizi/src/features/transaction/presentation/csv_export.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_filter_bar.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/grouped_transaction_list.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/no_results.dart';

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
    ref.read(transactionFilterProvider.notifier).update(change);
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
    ref.read(transactionFilterProvider.notifier).clear();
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
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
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
          FilterBar(filter: filter, onChanged: _update, onClear: _clearAll),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) => transactions.isEmpty
                  ? NoTransactionResults(
                      canClear: !filter.isEmpty,
                      onClear: _clearAll,
                    )
                  : GroupedTransactionList(transactions: transactions),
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
