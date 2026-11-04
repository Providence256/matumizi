import 'package:expense_tracker/models/account.dart';
import 'dart:async';

import 'package:expense_tracker/features/authentication/domain/app_user.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/persistence/session.dart';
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

  /// Setup is done when the flag is set or an account exists (see
  /// HiveDataStore.didAddFirstAccount): either can arrive from the cloud
  /// while the setup screens show, and must take the user to Home.
  void _watchFlags(String? uid) {
    for (final s in _setup) {
      s.cancel();
    }
    _setup.clear();
    if (uid == null) return;
    _setup
      ..add(
        Hive.box<bool>(
          HiveDataStore.userBoxName(HiveDataStore.flagBoxName, uid),
        ).watch(key: HiveDataStore.didAddFirstAccountKey).listen((_) {
          notifyListeners();
        }),
      )
      ..add(
        Hive.box<Account>(
          HiveDataStore.userBoxName(HiveDataStore.accountBoxName, uid),
        ).watch().listen((_) => notifyListeners()),
      );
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
