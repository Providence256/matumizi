import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/review/data/review_repository.dart';
import 'package:matumizi/src/features/review/domain/review_policy.dart';

/// Asks for a store review at good moments, following [ReviewPolicy].
///
/// Never a question first ("Do you like the app?") to only send the happy
/// ones, and never a reward for a review: both are forbidden by the stores.
class ReviewService {
  ReviewService({
    required ReviewRepository repository,
    required int Function() transactionCount,
    required Future<String> Function() version,
    DateTime Function()? now,
    this.askDelay = const Duration(seconds: 1),
  }) : _repository = repository,
       _transactionCount = transactionCount,
       _version = version,
       _now = now ?? DateTime.now;

  final ReviewRepository _repository;
  final int Function() _transactionCount;
  final Future<String> Function() _version;
  final DateTime Function() _now;

  /// Wait before the window shows, so it comes after the screen closes
  /// rather than over it.
  final Duration askDelay;

  /// Whether the About screen can offer "Rate the app": always on Android,
  /// on iOS once the App Store ID is known.
  bool canOpenStoreListing({required bool isIOS}) =>
      !isIOS || _repository.appStoreId != null;

  /// At start-up: the 7 days are counted from the first opening.
  Future<void> recordFirstOpen() =>
      _guard('record first open', () => _repository.recordFirstOpen(_now()));

  /// After something went well: a transaction saved, a goal reached. Does
  /// nothing most of the time.
  Future<void> onPositiveMoment() => _guard('ask for review', () async {
    final version = await _version();
    final now = _now();
    final ask = ReviewPolicy.shouldAsk(
      history: _repository.read(),
      now: now,
      transactionCount: _transactionCount(),
      version: version,
    );
    if (!ask || !await _repository.isAvailable()) return;
    // Recorded first: if the window fails, it is not asked again at once.
    await _repository.recordAsked(now, version);
    await Future<void>.delayed(askDelay);
    await _repository.requestReview();
  });

  /// From the About screen.
  Future<void> openStoreListing() =>
      _guard('open store listing', _repository.openStoreListing);

  /// A review is never worth an error shown or reported: only logged.
  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } catch (e, st) {
      log('Could not $what', name: 'Review', error: e, stackTrace: st);
    }
  }
}

/// Null (no review requests) unless the real app sets it up: tests and the
/// demo mode (store captures) never ask.
final reviewServiceProvider = Provider<ReviewService?>((ref) => null);
