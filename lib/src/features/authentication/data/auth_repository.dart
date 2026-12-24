import 'package:clock/clock.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:matumizi/src/features/authentication/data/auth_exception.dart';

export 'package:matumizi/src/features/authentication/data/auth_exception.dart';

class AuthRepository {
  AuthRepository(this._auth, [GoogleSignIn? google])
    : _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  /// The Google client reads its ids from google-services.json (Android)
  /// and Info.plist (iOS); initialised once, on first use.
  Future<void>? _googleReady;
  Future<void> _initGoogle() => _googleReady ??= _google.initialize();

  /// Sign-in and sign-out only: drives the router's redirects.
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().map((user) => _convertUser(user));
  }

  /// Also emits when the profile changes (e.g. the name is edited), for
  /// screens that show it.
  Stream<AppUser?> userChanges() {
    return _auth.userChanges().map((user) => _convertUser(user));
  }

  AppUser? get currentUser => _convertUser(_auth.currentUser);

  /// The signed-in account was created before this session (a sign-in on
  /// a new phone, not a sign-up): its data is waiting in the cloud.
  bool get isExistingUser {
    final created = _auth.currentUser?.metadata.creationTime;
    return created != null &&
        clock.now().difference(created) > const Duration(minutes: 2);
  }

  AppUser? _convertUser(User? user) => user == null
      ? null
      : AppUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
          // Only email/password accounts need the link: Google and Apple
          // have already checked the address.
          emailVerified:
              user.emailVerified ||
              !user.providerData.any((p) => p.providerId == 'password'),
        );

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  /// Creates the account, stores [name] in its Firebase profile and sends
  /// the address confirmation link, written in [languageCode].
  Future<void> signUp(
    String email,
    String password, {
    String? name,
    String? languageCode,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final trimmed = name?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        await credential.user?.updateDisplayName(trimmed);
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
    // The account exists and the user is signed in at this point: a failed
    // link must not report the sign-up as failed. The verification screen
    // that follows has a "Resend" button.
    try {
      await sendEmailVerification(languageCode: languageCode);
    } on AuthException {
      // Resent from the verification screen.
    }
  }

  /// Sends the "confirm your address" link to the signed-in user, written
  /// in [languageCode].
  Future<void> sendEmailVerification({String? languageCode}) async {
    final user = _auth.currentUser;
    if (user == null) throw AuthException(AuthErrorCode.other);
    try {
      if (languageCode != null) await _auth.setLanguageCode(languageCode);
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  /// Fetches the signed-in user again from Firebase (the link is opened
  /// outside the app) and returns whether the email is now verified.
  Future<bool> reloadUser() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
    return currentUser?.emailVerified ?? false;
  }

  /// Signs in with the Google account the user picks (creates the
  /// Firebase account the first time). Returns false if they cancelled.
  Future<bool> signInWithGoogle() async {
    final credential = await _googleCredential();
    if (credential == null) return false;
    try {
      await _auth.signInWithCredential(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  /// Whether the signed-in account has a password (else it signs in with
  /// Google): deleting it asks for one or the other.
  bool get hasPassword =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ??
      false;

  /// The Google sign-in sheet, turned into a Firebase credential; null if
  /// the user closed it.
  Future<OAuthCredential?> _googleCredential() async {
    try {
      await _initGoogle();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw AuthException(AuthErrorCode.other);
      return GoogleAuthProvider.credential(idToken: idToken);
    } on GoogleSignInException catch (e) {
      return switch (e.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => null,
        // Missing ids or fingerprints (setup), or no screen to show it on.
        _ => throw AuthException(AuthErrorCode.other),
      };
    }
  }

  Future<void> updateDisplayName(String name) async {
    try {
      await _auth.currentUser?.updateDisplayName(name.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    // Also forget the Google account, so the next sign-in lets the user
    // pick one again (only if Google was used in this session).
    if (_googleReady != null) {
      try {
        await _google.signOut();
      } on GoogleSignInException {
        // Signed out of Firebase already, which is what matters.
      }
    }
  }

  /// Sends Firebase's "choose a new password" email, in [languageCode].
  ///
  /// An unknown email is not an error: telling it apart would let anyone
  /// find out which emails have an account.
  Future<void> sendPasswordResetEmail(
    String email, {
    String? languageCode,
  }) async {
    try {
      if (languageCode != null) await _auth.setLanguageCode(languageCode);
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return;
      throw AuthException.fromFirebase(e);
    }
  }

  /// Asks Firebase whether the signed-in account still exists. The app
  /// otherwise keeps its session even after the account was deleted
  /// elsewhere (the deletion web page) or disabled by an administrator.
  Future<AccountStatus> checkAccount() async {
    final user = _auth.currentUser;
    if (user == null) return AccountStatus.signedOut;
    try {
      await user.reload();
      return AccountStatus.active;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'user-not-found' => AccountStatus.deleted,
        'user-disabled' => AccountStatus.disabled,
        'user-token-expired' || 'invalid-user-token' => AccountStatus.revoked,
        // Network and other errors: no answer, try again later.
        _ => AccountStatus.unknown,
      };
    }
  }

  /// Confirms the signed-in user's password. Firebase requires a recent
  /// sign-in before sensitive actions such as deleting the account.
  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw AuthException(AuthErrorCode.other);
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  /// Confirms the identity of a Google account, the way [reauthenticate]
  /// does with a password. Returns false if the user cancelled.
  Future<bool> reauthenticateWithGoogle() async {
    final user = _auth.currentUser;
    if (user == null) throw AuthException(AuthErrorCode.other);
    final credential = await _googleCredential();
    if (credential == null) return false;
    try {
      await user.reauthenticateWithCredential(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-mismatch') {
        throw AuthException(AuthErrorCode.wrongAccount);
      }
      throw AuthException.fromFirebase(e);
    }
  }

  /// Deletes the Firebase account, which also signs the user out.
  Future<void> deleteCurrentUser() async {
    try {
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance);
});

final authStatechangeProvider = StreamProvider<AppUser?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges();
});

/// The signed-in user, updated when their profile changes.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.userChanges();
});
