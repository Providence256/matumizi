import 'package:clock/clock.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction_filter.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'all_transactions_providers.g.dart';

/// Search and filters of the All transactions screen.
@Riverpod(name: 'transactionFilterProvider')
class TransactionFilterController extends _$TransactionFilterController {
  @override
  TransactionFilter build() => const TransactionFilter();

  void update(TransactionFilter Function(TransactionFilter) change) =>
      state = change(state);

  void clear() => state = const TransactionFilter();
}

/// Transactions matching the current search and filters, newest first.
final filteredTransactionsProvider =
    Provider.autoDispose<AsyncValue<List<Transaction>>>((ref) {
      final filter = ref.watch(transactionFilterProvider);
      final categories = ref.watch(categoriesListProvider).value ?? const [];
      final titles = {for (final c in categories) c.id: c.searchableTitle()};

      return ref
          .watch(transactionListProvider)
          .whenData(
            (transactions) => filter.apply(
              transactions,
              now: clock.now(),
              categoryTitle: (id) => titles[id] ?? '',
            ),
          );
    });
