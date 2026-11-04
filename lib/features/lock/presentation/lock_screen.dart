import 'dart:async';

import 'package:expense_tracker/features/authentication/presentation/auth_controller.dart';
import 'package:expense_tracker/features/lock/application/app_lock_controller.dart';
import 'package:expense_tracker/features/lock/presentation/widgets/pin_pad.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// Shown over the app while it is locked.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _wrong = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Offers the fingerprint straight away, like banking apps.
    WidgetsBinding.instance.addPostFrameCallback((_) => _biometrics());
    // Refreshes the "try again in" countdown.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_waitLeft() != null && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration? _waitLeft() {
    final until = ref.read(appLockProvider).lockedUntil;
    if (until == null) return null;
    final left = until.difference(DateTime.now());
    return left.isNegative ? null : left;
  }

  Future<void> _biometrics() async {
    if (!mounted || !ref.read(appLockProvider).biometrics) return;
    await ref
        .read(appLockProvider.notifier)
        .unlockWithBiometrics(context.l10n.unlockReason);
  }

  Future<void> _pin(String pin) async {
    final result = await ref.read(appLockProvider.notifier).unlockWithPin(pin);
    if (!mounted) return;
    setState(() => _wrong = result != PinCheck.correct);
  }

  Future<void> _forgotPin() async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.forgotPin),
        content: Text(l10n.forgotPinMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    // Closing the session also turns the lock off (see main.dart).
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lock = ref.watch(appLockProvider);
    final wait = _waitLeft();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.lock_1,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                PinPad(
                  title: l10n.enterPin,
                  enabled: wait == null,
                  isError: wait != null || _wrong,
                  message: wait != null
                      ? l10n.tryAgainIn(wait.inSeconds + 1)
                      : _wrong
                      ? l10n.wrongPin
                      : null,
                  onCompleted: _pin,
                  extraKey: lock.biometrics
                      ? IconButton(
                          onPressed: _biometrics,
                          icon: Icon(
                            Icons.fingerprint,
                            size: 34,
                            semanticLabel: l10n.useBiometrics,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: _forgotPin, child: Text(l10n.forgotPin)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
