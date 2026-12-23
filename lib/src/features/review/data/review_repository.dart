import 'package:hive/hive.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:matumizi/src/features/review/domain/review_policy.dart';

/// The store's review window (in_app_review) and the history of requests,
/// kept in the phone's preferences (not per account: the store account is
/// the phone's).
class ReviewRepository {
  ReviewRepository({
    required InAppReview inAppReview,
    required Box<String> preferences,
    this.appStoreId,
  }) : _inAppReview = inAppReview,
       _preferences = preferences;

  final InAppReview _inAppReview;
  final Box<String> _preferences;

  /// The app's Apple ID in App Store Connect, needed to open its App Store
  /// page. Unused on Android.
  final String? appStoreId;

  static const firstOpenKey = 'review.firstOpen';
  static const lastAskedKey = 'review.lastAsked';
  static const lastAskedVersionKey = 'review.lastAskedVersion';

  ReviewHistory read() => ReviewHistory(
    firstOpen: _date(firstOpenKey),
    lastAsked: _date(lastAskedKey),
    lastAskedVersion: _preferences.get(lastAskedVersionKey),
  );

  /// Remembers [now] as the first opening, unless one is already known.
  Future<void> recordFirstOpen(DateTime now) async {
    if (_preferences.containsKey(firstOpenKey)) return;
    await _preferences.put(firstOpenKey, now.toIso8601String());
  }

  Future<void> recordAsked(DateTime now, String version) async {
    await _preferences.put(lastAskedKey, now.toIso8601String());
    await _preferences.put(lastAskedVersionKey, version);
  }

  /// Whether the store's window can show (Play Store or App Store app
  /// present, supported system).
  Future<bool> isAvailable() => _inAppReview.isAvailable();

  /// Asks the store to show its review window. The store may show nothing
  /// and never says whether it did.
  Future<void> requestReview() => _inAppReview.requestReview();

  /// Opens the app's page in the store, where a review can be written.
  Future<void> openStoreListing() =>
      _inAppReview.openStoreListing(appStoreId: appStoreId);

  DateTime? _date(String key) {
    final value = _preferences.get(key);
    return value == null ? null : DateTime.tryParse(value);
  }
}
