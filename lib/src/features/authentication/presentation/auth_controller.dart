import 'dart:async';

import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

/// Sign-in, sign-up, name change and sign-out. Each method returns whether
/// it succeeded; the error, if any, is in the state.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() {}

  Future<bool> submit(
    String email,
    String password, {
    required bool isSignUp,
    String? name,
    String? languageCode,
  }) {
    final repository = ref.read(authRepositoryProvider);
    return _run(
      () => isSignUp
          ? repository.signUp(
              email,
              password,
              name: name,
              languageCode: languageCode,
            )
          : repository.signIn(email, password),
    );
  }

  /// "Continue with Google". Closing the Google sheet is not an error.
  Future<bool> signInWithGoogle() {
    final repository = ref.read(authRepositoryProvider);
    return _run(repository.signInWithGoogle);
  }

  Future<bool> updateName(String name) {
    final repository = ref.read(authRepositoryProvider);
    return _run(() => repository.updateDisplayName(name));
  }

  Future<bool> signOut() {
    final repository = ref.read(authRepositoryProvider);
    return _run(repository.signOut);
  }

  Future<bool> _run(Future<Object?> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(() async {
      await action();
    });
    state = result;
    return !result.hasError;
  }
}
