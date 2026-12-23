import 'package:in_app_review/in_app_review.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';

/// The store's review window, recorded instead of shown.
class FakeInAppReview implements InAppReview {
  bool available = true;
  int requests = 0;
  final listings = <String?>[];

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing({
    String? appStoreId,
    String? microsoftStoreId,
  }) async => listings.add(appStoreId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Counts the positive moments instead of asking for a review.
class CountingReviewService implements ReviewService {
  int moments = 0;

  @override
  Future<void> onPositiveMoment() async => moments++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
