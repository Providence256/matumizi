import 'dart:async';

import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'verify_email_controller.g.dart';

/// The "Verify your email" screen: resends the link and checks whether it
/// was opened. Each method returns whether it succeeded; the error, if any,
/// is in the state.
@riverpod
class VerifyEmailController extends _$VerifyEmailController {
  @override
  FutureOr<void> build() {}

  /// Sends the link again, written in [languageCode].
  Future<bool> resend({required String languageCode}) => _run(
    () => ref
        .read(authRepositoryProvider)
        .sendEmailVerification(languageCode: languageCode),
  );

  /// Whether the link was opened. [silent] checks (when the user comes back
  /// to the app) leave the state alone, so a network blip shows no error.
  Future<bool> check({bool silent = false}) async {
    final repository = ref.read(authRepositoryProvider);
    if (silent) {
      try {
        return await repository.reloadUser();
      } on AuthException {
        return false;
      }
    }
    var verified = false;
    await _run(() async => verified = await repository.reloadUser());
    return verified;
  }

  /// "Use another address": back to the sign-in screen.
  Future<bool> signOut() => _run(ref.read(authRepositoryProvider).signOut);

  Future<bool> _run(Future<Object?> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(() async {
      await action();
    });
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
