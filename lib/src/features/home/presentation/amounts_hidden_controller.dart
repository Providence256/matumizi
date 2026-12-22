import 'package:matumizi/src/features/home/data/amounts_visibility_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'amounts_hidden_controller.g.dart';

/// "Hide amounts" on the Home card (the eye icon), for checking the app in
/// public.
@Riverpod(keepAlive: true, name: 'amountsHiddenProvider')
class AmountsHiddenController extends _$AmountsHiddenController {
  @override
  bool build() => ref.watch(amountsVisibilityRepositoryProvider).loadHidden();

  Future<void> toggle() async {
    state = !state;
    await ref.read(amountsVisibilityRepositoryProvider).saveHidden(state);
  }
}

/// What replaces an amount while hidden.
const hiddenAmount = '••••••';
