import 'package:expense_tracker/features/authentication/domain/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthRepository {
  AuthRepository(this._auth);

  final FirebaseAuth _auth;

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
        DateTime.now().difference(created) > const Duration(minutes: 2);
  }

  AppUser? _convertUser(User? user) => user == null
      ? null
      : AppUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  /// Creates the account and stores [name] in its Firebase profile.
  Future<void> signUp(String email, String password, {String? name}) async {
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

  /// Deletes the Firebase account, which also signs the user out.
  Future<void> deleteCurrentUser() async {
    try {
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }
}

enum AuthErrorCode {
  invalidCredentials,
  emailInUse,
  invalidEmail,
  weakPassword,
  userDisabled,
  tooManyRequests,
  network,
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
      _ => AuthErrorCode.other,
    });
  }

  final AuthErrorCode code;

  @override
  String toString() => 'AuthException(${code.name})';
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
