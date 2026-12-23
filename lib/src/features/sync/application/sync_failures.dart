import 'dart:async';

import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/sync/data/sync_errors.dart';

/// Where every sync failure goes (data, settings, receipt photos).
///
/// - Offline, a slow server: normal, the sync tries again. Only logged.
/// - Anything else (a write refused by the server, App Check, a quota):
///   the change may not be in the cloud, and Firestore may even undo it
///   on this phone. Sent to Crashlytics, and [problems] tells the app,
///   which tells the user, at most once per [quietPeriod].
class SyncFailures {
  SyncFailures({
    this.logger = const ErrorLogger(),
    this.isTransient = isTransientSyncError,
    this.quietPeriod = const Duration(minutes: 5),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ErrorLogger logger;
  final bool Function(Object error) isTransient;
  final Duration quietPeriod;
  final DateTime Function() _now;

  final _problems = StreamController<void>.broadcast();
  DateTime? _lastTold;

  /// One event each time the user should hear about a problem.
  Stream<void> get problems => _problems.stream;

  void report(Object error, StackTrace stackTrace, {required String where}) {
    if (isTransient(error)) {
      logger.logError(error, stackTrace, message: where, expected: true);
      return;
    }
    logger.logError(error, stackTrace, message: where);

    final now = _now();
    final last = _lastTold;
    if (last != null && now.difference(last) < quietPeriod) return;
    _lastTold = now;
    _problems.add(null);
  }
}
