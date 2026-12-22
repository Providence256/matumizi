import 'package:flutter/foundation.dart';
import 'package:matumizi/src/exceptions/crash_reporter.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';

/// Catches what nothing else caught: errors in the framework (a build or a
/// layout that throws) and errors no `try` or `Future` handled.
void installCrashHandlers({
  required ErrorLogger logger,
  required CrashReporter reporter,
}) {
  FlutterError.onError = (details) {
    // Still in the console, as without a handler.
    FlutterError.presentError(details);
    reporter.recordFlutterError(details).ignore();
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.logFatal(error, stackTrace, message: 'Uncaught error');
    return true;
  };
}
