import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/exceptions/crash_handlers.dart';
import 'package:matumizi/src/exceptions/crash_reporter.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';

class FakeCrashReporter implements CrashReporter {
  final errors = <({Object error, String reason, bool fatal})>[];
  final flutterErrors = <FlutterErrorDetails>[];
  final logs = <String>[];
  final screens = <String>[];
  String? userId;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    required String reason,
    bool fatal = false,
  }) async => errors.add((error: error, reason: reason, fatal: fatal));

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async =>
      flutterErrors.add(details);

  @override
  Future<void> log(String message) async => logs.add(message);

  @override
  Future<void> setUserId(String? uid) async => userId = uid;

  @override
  Future<void> setScreen(String screen) async => screens.add(screen);
}

void main() {
  group('redact', () {
    test('removes e-mail addresses', () {
      expect(
        redact('No user for amani.k+test@mail.example.cd (code 17011)'),
        'No user for <email> (code 17011)',
      );
    });

    test('RedactedError keeps the type and the cleaned text', () {
      final error = RedactedError(StateError('a@b.co is signed out'));
      expect(error.type, 'StateError');
      expect(error.toString(), 'StateError: Bad state: <email> is signed out');
    });
  });

  group('ErrorLogger', () {
    late FakeCrashReporter reporter;
    late ErrorLogger logger;

    setUp(() {
      reporter = FakeCrashReporter();
      logger = ErrorLogger(reporter);
    });

    test('reports an unexpected error with what was being done', () {
      logger.logError(StateError('x'), StackTrace.current, message: 'Sync');

      expect(reporter.errors, hasLength(1));
      expect(reporter.errors.single.reason, 'Sync');
      expect(reporter.errors.single.fatal, isFalse);
    });

    test('keeps an expected failure as a trace only', () {
      logger.logError(
        const FormatException('offline'),
        null,
        message: 'Rates',
        expected: true,
      );

      expect(reporter.errors, isEmpty);
      expect(reporter.logs, ['Rates: FormatException']);
    });

    test('never reports an error already shown to the user', () {
      logger.logAppException(AppException.accountNotFound);

      expect(reporter.errors, isEmpty);
      expect(reporter.logs, isEmpty);
    });

    test('reports an uncaught error as fatal', () {
      logger.logFatal(StateError('x'), null, message: 'Uncaught error');

      expect(reporter.errors.single.fatal, isTrue);
    });

    test('without a reporter, only logs', () {
      expect(
        () => const ErrorLogger().logError('x', null, message: 'm'),
        returnsNormally,
      );
    });
  });

  group('installCrashHandlers', () {
    late FakeCrashReporter reporter;
    late FlutterExceptionHandler? previousFlutter;
    late ErrorCallback? previousPlatform;

    setUp(() {
      reporter = FakeCrashReporter();
      previousFlutter = FlutterError.onError;
      previousPlatform = PlatformDispatcher.instance.onError;
      installCrashHandlers(logger: ErrorLogger(reporter), reporter: reporter);
    });

    tearDown(() {
      FlutterError.onError = previousFlutter;
      PlatformDispatcher.instance.onError = previousPlatform;
    });

    test('framework errors are reported', () {
      final details = FlutterErrorDetails(
        exception: StateError('build failed'),
        silent: true,
      );
      FlutterError.onError!(details);

      expect(reporter.flutterErrors, [details]);
    });

    test('uncaught errors are reported as fatal and handled', () {
      final handled = PlatformDispatcher.instance.onError!(
        StateError('lost'),
        StackTrace.current,
      );

      expect(handled, isTrue);
      expect(reporter.errors.single.fatal, isTrue);
      expect(reporter.errors.single.reason, 'Uncaught error');
    });
  });
}
