/// What this phone remembers about store review requests.
class ReviewHistory {
  const ReviewHistory({
    required this.firstOpen,
    this.lastAsked,
    this.lastAskedVersion,
  });

  /// When the app was first opened on this phone (null: not recorded yet).
  final DateTime? firstOpen;

  /// When the store's review window was last asked for.
  final DateTime? lastAsked;

  /// The app version (e.g. "1.0.0") it was asked in.
  final String? lastAskedVersion;
}

/// When the app may ask the store for a review: only people who have used
/// it for a while, and rarely. The stores add their own limits on top (iOS
/// shows the window at most 3 times a year, Android decides alone).
abstract final class ReviewPolicy {
  static const minDaysSinceFirstOpen = 7;
  static const minTransactions = 10;
  static const minDaysBetweenRequests = 120;

  /// Whether a positive moment (a transaction saved, a goal reached) may
  /// ask for a review now. Never on the first days, never twice in the
  /// same [version], and at least 120 days between two requests.
  static bool shouldAsk({
    required ReviewHistory history,
    required DateTime now,
    required int transactionCount,
    required String version,
  }) {
    final firstOpen = history.firstOpen;
    if (firstOpen == null) return false;
    if (now.difference(firstOpen).inDays < minDaysSinceFirstOpen) {
      return false;
    }
    if (transactionCount < minTransactions) return false;
    if (history.lastAskedVersion == version) return false;
    final lastAsked = history.lastAsked;
    if (lastAsked != null &&
        now.difference(lastAsked).inDays < minDaysBetweenRequests) {
      return false;
    }
    return true;
  }
}
