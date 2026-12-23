import 'dart:async';

import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';

/// [AuthRepository] in memory, without Firebase: for the demo mode.
///
/// Starts signed in as [user] (e-mail verified), or signed out with
/// [signedIn] false (integration tests: sign-up). Signing in again with any
/// e-mail and password, or with Google, gives the same user back.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user, bool signedIn = true})
    : _user = signedIn ? user ?? demoUser : null {
    _controller.add(_user);
  }

  static const demoUser = AppUser(
    uid: 'demo',
    email: 'amani@example.com',
    displayName: 'Amani',
  );

  AppUser? _user;
  final _controller = StreamController<AppUser?>.broadcast(sync: true);

  void _set(AppUser? user) {
    _user = user;
    _controller.add(user);
  }

  /// The current user first, then each change (like Firebase's streams).
  Stream<AppUser?> _changes() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Stream<AppUser?> authStateChanges() => _changes();

  @override
  Stream<AppUser?> userChanges() => _changes();

  @override
  AppUser? get currentUser => _user;

  /// A demo account is new: no data is waiting in a cloud.
  @override
  bool get isExistingUser => false;

  @override
  bool get hasPassword => true;

  @override
  Future<void> signIn(String email, String password) async => _set(demoUser);

  @override
  Future<void> signUp(
    String email,
    String password, {
    String? name,
    String? languageCode,
  }) async =>
      _set(AppUser(uid: demoUser.uid, email: email.trim(), displayName: name));

  @override
  Future<bool> signInWithGoogle() async {
    _set(demoUser);
    return true;
  }

  @override
  Future<void> sendEmailVerification({String? languageCode}) async {}

  @override
  Future<bool> reloadUser() async => true;

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _user;
    if (user == null) return;
    _set(
      AppUser(
        uid: user.uid,
        email: user.email,
        displayName: name.trim(),
        photoUrl: user.photoUrl,
        emailVerified: user.emailVerified,
      ),
    );
  }

  @override
  Future<void> signOut() async => _set(null);

  @override
  Future<void> sendPasswordResetEmail(
    String email, {
    String? languageCode,
  }) async {}

  @override
  Future<AccountStatus> checkAccount() async =>
      _user == null ? AccountStatus.signedOut : AccountStatus.active;

  @override
  Future<void> reauthenticate(String password) async {}

  @override
  Future<bool> reauthenticateWithGoogle() async => true;

  @override
  Future<void> deleteCurrentUser() async => _set(null);
}
