import 'package:matumizi/src/features/account/domain/account.dart';
import 'dart:async';

import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Re-runs the router's redirect when sign-in, the open session, or the
/// current user's "first account added" flag change.
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Ref ref, Stream<AppUser?> authChanges) {
    _auth = authChanges.listen((_) => notifyListeners());
    ref.listen<String?>(sessionProvider, (_, uid) {
      _watchFlags(uid);
      notifyListeners();
    }, fireImmediately: true);
  }

  late final StreamSubscription<AppUser?> _auth;
  final _setup = <StreamSubscription<BoxEvent>>[];

  /// Whether setup was done when last checked.
  bool _setUp = false;

  /// Setup is done when the flag is set or an account exists (see
  /// HiveDataStore.didAddFirstAccount): either can arrive from the cloud
  /// while the setup screens show, and must take the user to Home.
  ///
  /// Only a change of that answer refreshes the router. Every saved
  /// transaction rewrites an account (its balance); refreshing then made
  /// go_router rebuild the pages on top, which lost the arguments they
  /// were opened with (the edited transaction became a new one).
  void _watchFlags(String? uid) {
    for (final s in _setup) {
      s.cancel();
    }
    _setup.clear();
    if (uid == null) return;
    final flags = Hive.box<bool>(
      HiveDataStore.userBoxName(HiveDataStore.flagBoxName, uid),
    );
    final accounts = Hive.box<Account>(
      HiveDataStore.userBoxName(HiveDataStore.accountBoxName, uid),
    );
    bool isSetUp() =>
        (flags.get(HiveDataStore.didAddFirstAccountKey) ?? false) ||
        accounts.isNotEmpty;
    _setUp = isSetUp();
    void onChange(BoxEvent _) {
      final setUp = isSetUp();
      if (setUp == _setUp) return;
      _setUp = setUp;
      notifyListeners();
    }

    _setup
      ..add(
        flags.watch(key: HiveDataStore.didAddFirstAccountKey).listen(onChange),
      )
      ..add(accounts.watch().listen(onChange));
  }

  @override
  void dispose() {
    _auth.cancel();
    for (final s in _setup) {
      s.cancel();
    }
    super.dispose();
  }
}
