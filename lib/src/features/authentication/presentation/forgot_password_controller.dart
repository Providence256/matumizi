import 'dart:async';

import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'forgot_password_controller.g.dart';

/// Sends the password reset email from the "Forgot password?" dialog.
@riverpod
class ForgotPasswordController extends _$ForgotPasswordController {
  @override
  FutureOr<void> build() {}

  /// The email is written in [languageCode]. Returns whether it was sent;
  /// the error, if any, is in the state.
  Future<bool> sendResetEmail(
    String email, {
    required String languageCode,
  }) async {
    final repository = ref.read(authRepositoryProvider);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () =>
          repository.sendPasswordResetEmail(email, languageCode: languageCode),
    );
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
