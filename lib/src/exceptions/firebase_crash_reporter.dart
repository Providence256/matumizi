import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:matumizi/src/exceptions/crash_reporter.dart';

/// [CrashReporter] sending to Firebase Crashlytics.
class FirebaseCrashReporter implements CrashReporter {
  FirebaseCrashReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  /// Off in debug builds: a developer's mistakes aren't users' crashes.
  /// Except in a build made to check Crashlytics
  /// (`--dart-define=CRASH_TEST=true`): release mode can't run on the iOS
  /// simulator.
  Future<void> enable() => _crashlytics.setCrashlyticsCollectionEnabled(
    !kDebugMode || const bool.fromEnvironment('CRASH_TEST'),
  );

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    required String reason,
    bool fatal = false,
  }) => _crashlytics.recordError(
    RedactedError(error),
    stackTrace,
    reason: reason,
    fatal: fatal,
    // Already in the developer log (ErrorLogger).
    printDetails: false,
  );

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) =>
      _crashlytics.recordFlutterFatalError(
        FlutterErrorDetails(
          exception: RedactedError(details.exception),
          stack: details.stack,
          library: details.library,
          context: details.context,
        ),
      );

  @override
  Future<void> log(String message) => _crashlytics.log(redact(message));

  @override
  Future<void> setUserId(String? uid) =>
      _crashlytics.setUserIdentifier(uid ?? '');

  /// In the report's keys (the screen at the time of the error) and in its
  /// logs (the screens visited just before).
  @override
  Future<void> setScreen(String screen) async {
    await _crashlytics.setCustomKey('screen', screen);
    await _crashlytics.log('Screen: $screen');
  }
}
