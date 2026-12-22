import 'dart:async';

import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Deletes the signed-in user's account and all their data, as Apple and
/// Google require for apps that let users create an account.
///
/// The order matters:
/// 1. confirm who it is (Firebase wants a recent sign-in): the password,
///    or the Google account for accounts without one;
/// 2. stop syncing, or deleting the local copy would upload it again;
/// 3. erase the cloud data: offline, this fails and nothing is lost;
/// 4. delete the Firebase account (this signs the user out);
/// 5. erase the data on this device.
/// If 3 or 4 fails, syncing restarts and the user keeps everything.
class AccountDeletion {
  AccountDeletion({
    required this.auth,
    required this.stopSync,
    required this.restartSync,
    required this.deleteCloudData,
    required this.deleteLocalData,
  });

  final AuthRepository auth;
  final Future<void> Function() stopSync;
  final Future<void> Function(String uid) restartSync;
  final Future<void> Function(String uid) deleteCloudData;
  final Future<void> Function(String uid) deleteLocalData;

  /// Without [password], asks Google instead; closing the Google sheet
  /// throws [AuthErrorCode.cancelled] and deletes nothing.
  Future<void> delete({String? password}) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw AuthException(AuthErrorCode.other);

    if (password != null) {
      await auth.reauthenticate(password);
    } else if (!await auth.reauthenticateWithGoogle()) {
      throw AuthException(AuthErrorCode.cancelled);
    }

    await stopSync();
    try {
      await deleteCloudData(uid);
      await auth.deleteCurrentUser();
    } catch (_) {
      unawaited(restartSync(uid));
      rethrow;
    }

    await deleteLocalData(uid);
  }
}

/// Overridden in main(), which owns the sync and the storage.
final accountDeletionProvider = Provider<AccountDeletion>(
  (ref) =>
      throw UnimplementedError('accountDeletionProvider must be overridden'),
);
