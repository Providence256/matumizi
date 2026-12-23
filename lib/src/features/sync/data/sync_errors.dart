import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';

/// Firestore and Storage codes that only mean "not now": no network, a
/// slow or busy server. The sync tries again by itself.
const _transientCodes = {
  'unavailable',
  'deadline-exceeded',
  'aborted',
  'cancelled',
  'canceled',
  'retry-limit-exceeded',
};

/// True for a failure that goes away with the network (the "Offline"
/// badge covers it). False for one the server meant: a write refused by
/// the rules or App Check, a signed-out user, a full quota... The data is
/// then not in the cloud, and the user must be told.
bool isTransientSyncError(Object error) {
  if (error is SocketException ||
      error is TimeoutException ||
      error is HttpException) {
    return true;
  }
  if (error is FirebaseException) {
    if (_transientCodes.contains(error.code)) return true;
    // Storage reports a cut connection as "unknown".
    return error.plugin == 'firebase_storage' && error.code == 'unknown';
  }
  return false;
}
