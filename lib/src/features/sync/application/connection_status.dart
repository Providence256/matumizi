import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';

/// How long the cloud must stay out of reach before the app says so. At
/// start-up Firestore answers from its cache first, for a moment: no
/// "offline" flash on every launch.
const offlineDelay = Duration(seconds: 3);

/// [online] with the switches to offline held back by [delay] (and dropped
/// if the connection is back by then). Back online shows at once.
Stream<bool> settledOnline(
  Stream<bool> online, {
  Duration delay = offlineDelay,
}) {
  late final StreamController<bool> controller;
  StreamSubscription<bool>? subscription;
  Timer? pending;
  bool? last;

  void emit(bool value) {
    if (last == value) return;
    last = value;
    controller.add(value);
  }

  controller = StreamController<bool>(
    onListen: () {
      subscription = online.listen(
        (isOnline) {
          if (isOnline) {
            pending?.cancel();
            pending = null;
            emit(true);
          } else {
            pending ??= Timer(delay, () {
              pending = null;
              emit(false);
            });
          }
        },
        onError: controller.addError,
        onDone: () {
          pending?.cancel();
          controller.close();
        },
      );
    },
    onCancel: () {
      pending?.cancel();
      return subscription?.cancel();
    },
  );
  return controller.stream;
}

/// Whether the cloud answers, for user `uid`. Overridden in main()
/// (Firestore); without cloud sync (tests, demo) it always does.
final cloudReachabilityProvider = Provider<Stream<bool> Function(String uid)>(
  (ref) =>
      (_) => Stream.value(true),
);

/// False once the signed-in user's data can't reach the cloud for a few
/// seconds: changes are then kept on the phone until the network is back.
final isOnlineProvider = StreamProvider<bool>((ref) {
  final uid = ref.watch(sessionProvider);
  if (uid == null) return Stream.value(true);
  return settledOnline(ref.watch(cloudReachabilityProvider)(uid));
});
