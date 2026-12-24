import 'dart:async';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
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
    final analytics = ref.read(analyticsServiceProvider);
    return _run(() async {
      if (!isSignUp) {
        await repository.signIn(email, password);
        return;
      }
      await repository.signUp(
        email,
        password,
        name: name,
        languageCode: languageCode,
      );
      analytics.track(AnalyticsEvent.signUp(SignUpMethod.email));
    });
  }

  /// "Continue with Google". Closing the Google sheet is not an error.
  Future<bool> signInWithGoogle() {
    final repository = ref.read(authRepositoryProvider);
    final analytics = ref.read(analyticsServiceProvider);
    return _run(() async {
      final signedIn = await repository.signInWithGoogle();
      // A Google sign-in that just created the account is a sign-up.
      if (signedIn && !repository.isExistingUser) {
        analytics.track(AnalyticsEvent.signUp(SignUpMethod.google));
      }
    });
  }

  Future<bool> updateName(String name) {
    final repository = ref.read(authRepositoryProvider);
    return _run(() => repository.updateDisplayName(name));
  }

  Future<bool> signOut() {
    final repository = ref.read(authRepositoryProvider);
    return _run(repository.signOut);
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(() async {
      await action();
    });
    state = result;
    return !result.hasError;
  }
}
