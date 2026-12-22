import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';

/// Notices when the signed-in account stops existing outside the app (the
/// deletion web page, an administrator) and signs the user out.
///
/// Firebase keeps a session on the phone until its token expires (up to an
/// hour), so without this the app would go on as if nothing happened, and
/// could even upload its local copy again into the deleted account.
///
/// Checks at start-up, when the app comes back to the screen, and every
/// [interval] while it is on screen.
class AccountWatcher {
  AccountWatcher({
    required this.auth,
    required this.stopSync,
    required this.deleteLocalData,
    required this.onSignedOut,
    this.interval = const Duration(minutes: 1),
  });

  final AuthRepository auth;
  final Future<void> Function() stopSync;
  final Future<void> Function(String uid) deleteLocalData;

  /// Tells the user why they are back on the sign-in screen.
  final void Function(AccountStatus reason) onSignedOut;
  final Duration interval;

  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  bool _checking = false;

  void start() {
    _lifecycle = AppLifecycleListener(onResume: check);
    _timer = Timer.periodic(interval, (_) {
      // No network use while the app is in the background.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) check();
    });
    unawaited(check());
  }

  void dispose() {
    _timer?.cancel();
    _lifecycle?.dispose();
  }

  /// Asks Firebase once; signs out if the account is gone.
  Future<void> check() async {
    if (_checking) return;
    _checking = true;
    try {
      final uid = auth.currentUser?.uid;
      if (uid == null) return;
      final status = await auth.checkAccount();
      switch (status) {
        case AccountStatus.deleted:
          // Sync first: the local copy must not go back to the cloud.
          await stopSync();
          await auth.signOut();
          await deleteLocalData(uid);
          onSignedOut(status);
        case AccountStatus.disabled || AccountStatus.revoked:
          // The data still belongs to an existing account: only sign out.
          await auth.signOut();
          onSignedOut(status);
        case AccountStatus.active ||
            AccountStatus.signedOut ||
            AccountStatus.unknown:
          break;
      }
    } finally {
      _checking = false;
    }
  }
}
