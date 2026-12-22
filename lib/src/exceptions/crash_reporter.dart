import 'package:flutter/foundation.dart';

/// Where serious errors are sent once the app is in users' hands
/// (Crashlytics in production, nothing in tests).
///
/// Never given personal data: the error's text goes through [redact] and
/// the user is only known by their account's uid.
abstract interface class CrashReporter {
  /// A caught error the app couldn't recover from ([fatal]: the user was
  /// left with a broken screen or a lost action).
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    required String reason,
    bool fatal = false,
  });

  /// An error from the framework (build, layout, gestures).
  Future<void> recordFlutterError(FlutterErrorDetails details);

  /// A step that led up to an error, kept with the next report.
  Future<void> log(String message);

  /// The signed-in account's uid, null once signed out.
  Future<void> setUserId(String? uid);

  /// The screen now open, as its route's pattern (`/home/transaction/:id`,
  /// never the ids themselves).
  Future<void> setScreen(String screen);
}

/// An error reduced to its type and its text with personal data removed:
/// what [CrashReporter] sends instead of the original.
class RedactedError implements Exception {
  RedactedError(Object error)
    : type = error.runtimeType.toString(),
      text = redact(error.toString());

  final String type;
  final String text;

  @override
  String toString() => text.startsWith(type) ? text : '$type: $text';
}

final _email = RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+');

/// [text] without e-mail addresses, the one piece of personal data error
/// messages carry (Firebase Auth's, for instance). Amounts, notes and names
/// never appear in the app's own error texts.
String redact(String text) => text.replaceAll(_email, '<email>');
