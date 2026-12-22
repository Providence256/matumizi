import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';

/// Fixed debug token, so every developer phone and CI share the one
/// registered in the Firebase console (App Check > Apps > Manage debug
/// tokens): `flutter run --dart-define=APP_CHECK_DEBUG_TOKEN=<token>`.
/// Without it, the SDK makes one per install and logs it on first launch.
const _debugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

/// Proves to Firebase (Auth, Firestore) that requests come from this app
/// on a real device, not from a script using the public API key. Call
/// right after Firebase.initializeApp, before any other Firebase use.
///
/// Release: Play Integrity on Android, App Attest on iOS (DeviceCheck on
/// devices too old for it). Debug builds (emulators, simulators) use
/// debug tokens.
///
/// A failure is logged, not thrown: while App Check is not enforced in the
/// console the app works without a token, and once it is, the requests
/// are refused anyway.
Future<void> activateAppCheck(
  ErrorLogger logger, {
  FirebaseAppCheck? appCheck,
  bool debug = kDebugMode,
}) async {
  final token = _debugToken.isEmpty ? null : _debugToken;
  try {
    await (appCheck ?? FirebaseAppCheck.instance).activate(
      providerAndroid: debug
          ? AndroidDebugProvider(debugToken: token)
          : const AndroidPlayIntegrityProvider(),
      providerApple: debug
          ? AppleDebugProvider(debugToken: token)
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  } catch (e, st) {
    logger.logError(e, st, message: 'Activate App Check', expected: true);
  }
}
