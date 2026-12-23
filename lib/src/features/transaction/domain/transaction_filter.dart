import 'package:matumizi/src/utils/search_text.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

enum FilterPeriod {
  all,
  thisMonth,
  lastMonth,
  last3Months,
  thisYear,

  /// Dates picked by the user, see [TransactionFilter.customRange].
  custom;

  /// [start, end) of the period around [now], or null for "all time" and
  /// [custom] (whose dates live in the filter).
  ({DateTime start, DateTime end})? rangeFor(DateTime now) => switch (this) {
    all || custom => null,
    thisMonth => (
      start: DateTime(now.year, now.month),
      end: DateTime(now.year, now.month + 1),
    ),
    lastMonth => (
      start: DateTime(now.year, now.month - 1),
      end: DateTime(now.year, now.month),
    ),
    last3Months => (
      start: DateTime(now.year, now.month - 2),
      end: DateTime(now.year, now.month + 1),
    ),
    thisYear => (start: DateTime(now.year), end: DateTime(now.year + 1)),
  };
}

/// Search and filters of the "All transactions" screen.
class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.type,
    this.period = FilterPeriod.all,
    this.accountIds = const {},
    this.categoryIds = const {},
    this.customRange,
  });

  final String query;

  /// Null means both expenses and income.
  final TransactionType? type;
  final FilterPeriod period;

  /// Empty means every account / category.
  final Set<String> accountIds;
  final Set<String> categoryIds;

  /// [start, end) used when [period] is [FilterPeriod.custom].
  final ({DateTime start, DateTime end})? customRange;

  /// Filter for the whole calendar days [first] to [last], both included.
  static ({DateTime start, DateTime end}) daysRange(
    DateTime first,
    DateTime last,
  ) => (
    start: DateTime(first.year, first.month, first.day),
    end: DateTime(last.year, last.month, last.day + 1),
  );

  /// The [start, end) range applied, or null when not filtering by date.
  ({DateTime start, DateTime end})? rangeFor(DateTime now) =>
      period == FilterPeriod.custom ? customRange : period.rangeFor(now);

  /// Number of filters set, search excluded (for the "Filters (2)" badge).
  int get activeCount =>
      (type != null ? 1 : 0) +
      (period != FilterPeriod.all ? 1 : 0) +
      (accountIds.isNotEmpty ? 1 : 0) +
      (categoryIds.isNotEmpty ? 1 : 0);

  bool get isEmpty => activeCount == 0 && query.trim().isEmpty;

  TransactionFilter copyWith({
    String? query,
    TransactionType? Function()? type,
    FilterPeriod? period,
    Set<String>? accountIds,
    Set<String>? categoryIds,
    ({DateTime start, DateTime end})? customRange,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      // A function so the type can be reset to null ("all").
      type: type != null ? type() : this.type,
      period: period ?? this.period,
      accountIds: accountIds ?? this.accountIds,
      categoryIds: categoryIds ?? this.categoryIds,
      customRange: customRange ?? this.customRange,
    );
  }

  /// Keeps the matching transactions, newest first.
  ///
  /// The search looks at the comment, the category title (via
  /// [categoryTitle]) and the amount, ignoring case.
  List<Transaction> apply(
    Iterable<Transaction> transactions, {
    required DateTime now,
    required String Function(String categoryId) categoryTitle,
  }) {
    final range = rangeFor(now);
    // Case and accents ignored: "cafe" finds "Café".
    final search = foldForSearch(query);

    // Folded once per category, not once per transaction: this runs at
    // every letter typed, over all the transactions.
    final titles = <String, String>{};

    bool matchesSearch(Transaction t) {
      if (search.isEmpty) return true;
      return foldForSearch(t.comment ?? '').contains(search) ||
          titles
              .putIfAbsent(
                t.categoryId,
                () => foldForSearch(categoryTitle(t.categoryId)),
              )
              .contains(search) ||
          t.amountInAccountCurr.toStringAsFixed(2).contains(search);
    }

    final result = transactions.where((t) {
      if (type != null && t.type != type) return false;
      if (range != null &&
          (t.date.isBefore(range.start) || !t.date.isBefore(range.end))) {
        return false;
      }
      if (accountIds.isNotEmpty && !accountIds.contains(t.accountId)) {
        return false;
      }
      if (categoryIds.isNotEmpty && !categoryIds.contains(t.categoryId)) {
        return false;
      }
      return matchesSearch(t);
    }).toList();

    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }
}

/// Transactions of one calendar day.
class DayGroup {
  const DayGroup(this.day, this.transactions);

  final DateTime day;
  final List<Transaction> transactions;
}

/// Splits newest-first [transactions] into days, keeping the order.
List<DayGroup> groupByDay(List<Transaction> transactions) {
  final groups = <DayGroup>[];
  for (final t in transactions) {
    final day = DateTime(t.date.year, t.date.month, t.date.day);
    if (groups.isEmpty || groups.last.day != day) {
      groups.add(DayGroup(day, []));
    }
    groups.last.transactions.add(t);
  }
  return groups;
}
