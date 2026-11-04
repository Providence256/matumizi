import 'package:expense_tracker/features/authentication/data/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class AuthController extends StateNotifier<AsyncValue> {
  AuthController({required this.authRepository}) : super(AsyncValue.data(null));

  final AuthRepository authRepository;

  Future<bool> submit(
    String email,
    String password, {
    required bool isSignUp,
    String? name,
  }) async {
    state = AsyncLoading();

    final value = await AsyncValue.guard(
      () => isSignUp
          ? authRepository.signUp(email, password, name: name)
          : authRepository.signIn(email, password),
    );

    state = value;

    return value.hasError == false;
  }

  Future<bool> updateName(String name) async {
    state = AsyncLoading();
    final value = await AsyncValue.guard(
      () => authRepository.updateDisplayName(name),
    );
    state = value;
    return value.hasError == false;
  }

  Future<bool> signOut() async {
    state = AsyncLoading();
    final value = await AsyncValue.guard(() => authRepository.signOut());

    state = value;

    return value.hasError == false;
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue>((ref) {
      final authRepository = ref.watch(authRepositoryProvider);
      return AuthController(authRepository: authRepository);
    });
