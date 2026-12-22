import 'package:firebase_auth/firebase_auth.dart';

/// What Firebase says about the signed-in account (see checkAccount).
enum AccountStatus {
  /// Still there: nothing to do.
  active,

  /// Deleted elsewhere: sign out and erase its data on this phone.
  deleted,

  /// Disabled by an administrator: sign out.
  disabled,

  /// The session was ended elsewhere (e.g. password changed): sign out.
  revoked,

  /// No one is signed in.
  signedOut,

  /// No answer (offline): ask again later.
  unknown,
}

enum AuthErrorCode {
  invalidCredentials,
  emailInUse,
  invalidEmail,
  weakPassword,
  userDisabled,
  tooManyRequests,
  network,

  /// The email already has an account with a password: sign in with it.
  differentSignInMethod,

  /// Google picked another account than the signed-in one.
  wrongAccount,

  /// The user closed the Google sheet: not an error to show.
  cancelled,
  other,
}

/// A sign-in/sign-up failure; its message is chosen at display time, in the
/// user's language (see errorMessage()).
class AuthException implements Exception {
  AuthException(this.code);

  factory AuthException.fromFirebase(FirebaseAuthException e) {
    return AuthException(switch (e.code) {
      // Recent Firebase projects return 'invalid-credential' for both a
      // wrong password and an unknown email (email enumeration protection).
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'user-mismatch' => AuthErrorCode.invalidCredentials,
      'email-already-in-use' => AuthErrorCode.emailInUse,
      'invalid-email' => AuthErrorCode.invalidEmail,
      'weak-password' => AuthErrorCode.weakPassword,
      'user-disabled' => AuthErrorCode.userDisabled,
      'too-many-requests' => AuthErrorCode.tooManyRequests,
      'network-request-failed' => AuthErrorCode.network,
      'account-exists-with-different-credential' =>
        AuthErrorCode.differentSignInMethod,
      _ => AuthErrorCode.other,
    });
  }

  final AuthErrorCode code;

  @override
  String toString() => 'AuthException(${code.name})';
}
