import 'dart:async';

import 'package:expense_tracker/features/authentication/domain/app_user.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// The uid of the user whose data is open, or null when signed out.
///
/// Follows Firebase sign-in: on sign-in it opens the user's boxes and runs
/// [onOpen] (first sync, default categories) *before* switching, so screens
/// never see a half-loaded account. Until then the app shows a loading
/// screen (see the router).
class SessionController extends StateNotifier<String?> {
  SessionController({
    required HiveDataStore dataStore,
    required Stream<AppUser?> authChanges,
    Future<void> Function(String uid)? onOpen,
    Future<void> Function()? onClose,
  }) : _dataStore = dataStore,
       _onOpen = onOpen,
       _onClose = onClose,
       super(null) {
    _subscription = authChanges.listen(_onUser);
  }

  /// A session that is already open, for tests.
  SessionController.fixed(super.uid)
    : _dataStore = null,
      _onOpen = null,
      _onClose = null;

  final HiveDataStore? _dataStore;
  final Future<void> Function(String uid)? _onOpen;
  final Future<void> Function()? _onClose;
  StreamSubscription<AppUser?>? _subscription;

  /// Bumped on each sign-in/out, so a slow opening that is overtaken by a
  /// sign-out doesn't switch to that user afterwards.
  int _generation = 0;

  Future<void> _onUser(AppUser? user) async {
    final uid = user?.uid;
    if (uid == state) return;
    final generation = ++_generation;

    if (state != null) {
      _dataStore?.closeSession();
      state = null;
      await _onClose?.call();
    }
    if (uid == null) return;

    await _dataStore?.openSession(uid);
    await _onOpen?.call(uid);
    if (generation == _generation) state = uid;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Overridden in main() with a controller wired to Firebase Auth. Signed
/// out by default (tests, previews).
final sessionProvider = StateNotifierProvider<SessionController, String?>(
  (ref) => SessionController.fixed(null),
);

/// One of the signed-in user's boxes. Watching the session rebuilds the
/// caller when the user changes; throws when signed out (no screen that
/// needs user data is reachable then).
Box<T> userBox<T>(Ref ref, String base) {
  final uid = ref.watch(sessionProvider);
  if (uid == null) throw StateError('No user session: sign in first');
  return Hive.box<T>(HiveDataStore.userBoxName(base, uid));
}
