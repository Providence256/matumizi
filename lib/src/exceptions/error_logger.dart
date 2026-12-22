import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/exceptions/crash_reporter.dart';

/// Writes errors to the developer log (`dart:developer`), never with
/// `print`. The single place every error goes through, and from here to
/// Crashlytics in production ([CrashReporter]).
class ErrorLogger {
  const ErrorLogger([this._reporter]);

  /// Null in tests and wherever a logger is made without one (defaults).
  final CrashReporter? _reporter;

  /// Severity levels of `package:logging`, understood by DevTools.
  static const warning = 900;
  static const severe = 1000;

  static const _name = 'matumizi';

  /// [message] says what was being done, e.g. "Sync accounts".
  /// [expected]: a failure the app recovers from on its own (offline,
  /// unsupported feature), logged as a warning.
  void logError(
    Object error,
    StackTrace? stackTrace, {
    required String message,
    bool expected = false,
  }) {
    log(
      message,
      name: _name,
      level: expected ? warning : severe,
      error: error,
      stackTrace: stackTrace,
    );
    final reporter = _reporter;
    if (reporter == null) return;
    // Expected failures (offline…) aren't bugs: only a trace kept with the
    // next report, which they may explain.
    if (expected) {
      reporter.log('$message: ${error.runtimeType}').ignore();
    } else {
      reporter.recordError(error, stackTrace, reason: message).ignore();
    }
  }

  /// An error that broke the app (uncaught): developer log and, in
  /// production, a fatal report.
  void logFatal(
    Object error,
    StackTrace? stackTrace, {
    required String message,
  }) {
    log(
      message,
      name: _name,
      level: severe,
      error: error,
      stackTrace: stackTrace,
    );
    _reporter
        ?.recordError(error, stackTrace, reason: message, fatal: true)
        .ignore();
  }

  /// An error already shown to the user (validation, not found…): kept as
  /// a warning, without a stack trace.
  void logAppException(AppException exception) {
    log(exception.name, name: _name, level: warning, error: exception);
  }
}

final errorLoggerProvider = Provider<ErrorLogger>((ref) => const ErrorLogger());
