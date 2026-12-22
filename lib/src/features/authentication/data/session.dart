import 'dart:async';

import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session.g.dart';

/// The uid of the user whose data is open, or null when signed out.
///
/// Follows Firebase sign-in: on sign-in it opens the user's boxes and runs
/// [onOpen] (first sync, default categories) *before* switching, so screens
/// never see a half-loaded account. Until then the app shows a loading
/// screen (see the router).
///
/// Signed out by default (tests, previews). Overridden at start-up
/// (app_bootstrap_firebase.dart) with a controller wired to Firebase Auth.
@Riverpod(keepAlive: true, name: 'sessionProvider')
class SessionController extends _$SessionController {
  SessionController({
    HiveDataStore? dataStore,
    Stream<AppUser?>? authChanges,
    Future<void> Function(String uid)? onOpen,
    Future<void> Function()? onClose,
  }) : _dataStore = dataStore,
       _authChanges = authChanges,
       _onOpen = onOpen,
       _onClose = onClose,
       _initialUid = null;

  /// A session that is already open, for tests.
  SessionController.fixed(String? uid)
    : _dataStore = null,
      _authChanges = null,
      _onOpen = null,
      _onClose = null,
      _initialUid = uid;

  final HiveDataStore? _dataStore;
  final Stream<AppUser?>? _authChanges;
  final Future<void> Function(String uid)? _onOpen;
  final Future<void> Function()? _onClose;
  final String? _initialUid;

  /// Bumped on each sign-in/out, so a slow opening that is overtaken by a
  /// sign-out doesn't switch to that user afterwards.
  int _generation = 0;

  @override
  String? build() {
    final subscription = _authChanges?.listen(_onUser);
    ref.onDispose(() => subscription?.cancel());
    return _initialUid;
  }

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
}

/// One of the signed-in user's boxes. Watching the session rebuilds the
/// caller when the user changes; throws when signed out (no screen that
/// needs user data is reachable then).
Box<T> userBox<T>(Ref ref, String base) {
  final uid = ref.watch(sessionProvider);
  if (uid == null) throw StateError('No user session: sign in first');
  return Hive.box<T>(HiveDataStore.userBoxName(base, uid));
}
