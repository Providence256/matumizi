import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/app_check.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';

class FakeAppCheck implements FirebaseAppCheck {
  AndroidAppCheckProvider? android;
  AppleAppCheckProvider? apple;
  bool fail = false;

  @override
  Future<void> activate({
    Object? webProvider,
    WebProvider? providerWeb,
    Object? androidProvider,
    AndroidAppCheckProvider? providerAndroid,
    Object? appleProvider,
    AppleAppCheckProvider? providerApple,
    Object? providerWindows,
  }) async {
    if (fail) throw Exception('no network');
    android = providerAndroid;
    apple = providerApple;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class RecordingLogger extends ErrorLogger {
  final messages = <String>[];

  @override
  void logError(
    Object error,
    StackTrace? stackTrace, {
    required String message,
    bool expected = false,
  }) => messages.add(message);
}

void main() {
  test('release builds use Play Integrity and App Attest', () async {
    final appCheck = FakeAppCheck();
    await activateAppCheck(
      const ErrorLogger(),
      appCheck: appCheck,
      debug: false,
    );

    expect(appCheck.android, isA<AndroidPlayIntegrityProvider>());
    expect(
      appCheck.apple,
      isA<AppleAppAttestWithDeviceCheckFallbackProvider>(),
    );
  });

  test('debug builds use debug tokens', () async {
    final appCheck = FakeAppCheck();
    await activateAppCheck(
      const ErrorLogger(),
      appCheck: appCheck,
      debug: true,
    );

    expect(appCheck.android, isA<AndroidDebugProvider>());
    expect(appCheck.apple, isA<AppleDebugProvider>());
  });

  test('a failure is logged, the app still starts', () async {
    final logger = RecordingLogger();
    await activateAppCheck(logger, appCheck: FakeAppCheck()..fail = true);

    expect(logger.messages, ['Activate App Check']);
  });
}
