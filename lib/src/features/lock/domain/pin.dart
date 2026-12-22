import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

const pinLength = 4;

/// A random salt, so two users with the same PIN get different hashes.
String newSalt() {
  final random = Random.secure();
  return base64Encode([for (var i = 0; i < 16; i++) random.nextInt(256)]);
}

/// The PIN is never stored, only this. Hashed many times so that trying
/// all 10 000 PINs against a stolen hash takes a while.
String hashPin(String pin, String salt, {int rounds = 10000}) {
  List<int> digest = utf8.encode('$salt:$pin');
  for (var i = 0; i < rounds; i++) {
    digest = sha256.convert(digest).bytes;
  }
  return base64Encode(digest);
}

/// How long to wait after [failedAttempts] wrong PINs in a row: free tries
/// at first, then 30 s, doubling with each new mistake, up to 15 minutes.
Duration? lockoutFor(int failedAttempts) {
  const freeAttempts = 5;
  if (failedAttempts < freeAttempts) return null;
  final seconds = 30 * pow(2, min(failedAttempts - freeAttempts, 5));
  return Duration(seconds: min(seconds.toInt(), 15 * 60));
}

/// When the app locks again after being left.
enum LockDelay {
  immediately(Duration.zero),
  oneMinute(Duration(minutes: 1)),
  fiveMinutes(Duration(minutes: 5));

  const LockDelay(this.duration);

  final Duration duration;
}
