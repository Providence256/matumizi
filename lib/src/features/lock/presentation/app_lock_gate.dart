import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/lock/presentation/lock_screen.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Covers the whole app with the lock screen while locked. The app below
/// stays alive, so unlocking returns exactly where the user was.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final lock = ref.read(appLockProvider.notifier);
    _lifecycle = AppLifecycleListener(
      onHide: lock.onLeave,
      onShow: lock.onReturn,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Signed out: nothing to protect, the sign-in screen shows.
    final locked =
        ref.watch(appLockProvider.select((s) => s.locked)) &&
        ref.watch(sessionProvider) != null;

    return Stack(
      children: [
        ExcludeSemantics(
          excluding: locked,
          child: TickerMode(enabled: !locked, child: widget.child),
        ),
        if (locked)
          Positioned.fill(
            // Its own navigator, for the "Forgot PIN?" dialog; without the
            // app's hero animations, which belong to the app's navigator.
            child: HeroControllerScope.none(
              child: Navigator(
                onGenerateRoute: (_) =>
                    MaterialPageRoute(builder: (_) => const LockScreen()),
              ),
            ),
          ),
      ],
    );
  }
}
