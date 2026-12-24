import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/fake_auth_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';

/// The tests' [AuthRepository]: the demo mode's [FakeAuthRepository] (a
/// user in memory), which also writes each call in [calls] and fails on
/// demand.
///
/// [calls] can be a list the test shares with other fakes, to check the
/// order of every step ("check", "stopSync", "signOut"…).
class RecordingAuth extends FakeAuthRepository {
  RecordingAuth({
    AppUser? user,
    super.signedIn,
    List<String>? calls,
    this.error,
    this.googleCancels = false,
    this.google = false,
    this.password,
    this.failDelete = false,
    this.status = AccountStatus.active,
    this.existingUser = false,
    bool? verified,
  }) : calls = calls ?? [],
       verified = verified ?? (user ?? testUser).emailVerified,
       super(user: user ?? testUser);

  static const testUser = AppUser(uid: 'alice', email: 'a@x.io');

  final List<String> calls;

  /// Thrown by sign-in, sign-up, Google and the password reset.
  final AuthException? error;

  /// The user closes the Google sheet.
  final bool googleCancels;

  /// Signed in with Google: no password.
  final bool google;

  /// The only password [reauthenticate] accepts; any one if null.
  final String? password;

  /// [deleteCurrentUser] fails as if offline.
  final bool failDelete;

  /// The Google account already had a Matumizi account (a sign-in, not a
  /// sign-up).
  final bool existingUser;

  @override
  bool get isExistingUser => existingUser;

  /// What [checkAccount] finds while signed in.
  AccountStatus status;

  /// Whether the e-mail is verified: what [reloadUser] finds.
  bool verified;

  @override
  AppUser? get currentUser {
    final user = super.currentUser;
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
      emailVerified: verified,
    );
  }

  @override
  bool get hasPassword => !google;

  void _fail() {
    if (error != null) throw error!;
  }

  @override
  Future<void> signIn(String email, String password) async {
    calls.add('signIn $email');
    _fail();
    await super.signIn(email, password);
  }

  @override
  Future<void> signUp(
    String email,
    String password, {
    String? name,
    String? languageCode,
  }) async {
    calls.add('signUp $email as $name in $languageCode');
    _fail();
    await super.signUp(email, password, name: name);
  }

  @override
  Future<bool> signInWithGoogle() async {
    calls.add('google');
    _fail();
    if (googleCancels) return false;
    return super.signInWithGoogle();
  }

  @override
  Future<void> sendPasswordResetEmail(
    String email, {
    String? languageCode,
  }) async {
    calls.add('reset ${email.trim()} in $languageCode');
    _fail();
  }

  @override
  Future<void> sendEmailVerification({String? languageCode}) async =>
      calls.add('verify in $languageCode');

  @override
  Future<bool> reloadUser() async {
    calls.add('reload');
    return verified;
  }

  @override
  Future<void> updateDisplayName(String name) async {
    calls.add('rename $name');
    await super.updateDisplayName(name);
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    await super.signOut();
  }

  @override
  Future<AccountStatus> checkAccount() async {
    calls.add('check');
    return currentUser == null ? AccountStatus.signedOut : status;
  }

  @override
  Future<void> reauthenticate(String password) async {
    calls.add('reauth');
    final expected = this.password;
    if (expected != null && password != expected) {
      throw AuthException(AuthErrorCode.invalidCredentials);
    }
  }

  @override
  Future<bool> reauthenticateWithGoogle() async {
    calls.add('reauthGoogle');
    return !googleCancels;
  }

  @override
  Future<void> deleteCurrentUser() async {
    calls.add('deleteUser');
    if (failDelete) throw AuthException(AuthErrorCode.network);
    await super.deleteCurrentUser();
  }
}
