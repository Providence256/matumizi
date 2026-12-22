import 'package:matumizi/src/features/lock/domain/app_lock_state.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/lock/presentation/widgets/pin_pad.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

enum PinSetupMode { enable, change, disable }

enum _Step { current, choose, confirm }

/// Turning the lock on (choose + confirm), changing the PIN (current +
/// choose + confirm) or turning it off (current).
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key, required this.mode});

  final PinSetupMode mode;

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  late _Step _step = widget.mode == PinSetupMode.enable
      ? _Step.choose
      : _Step.current;
  String? _chosen;
  String? _error;

  String _title() {
    final l10n = context.l10n;
    return switch (_step) {
      _Step.current => l10n.enterCurrentPin,
      _Step.choose => l10n.chooseNewPin,
      _Step.confirm => l10n.confirmNewPin,
    };
  }

  Future<void> _onPin(String pin) async {
    final l10n = context.l10n;
    final lock = ref.read(appLockProvider.notifier);

    switch (_step) {
      case _Step.current:
        final result = await lock.checkPin(pin);
        if (result != PinCheck.correct) {
          final until = ref.read(appLockProvider).lockedUntil;
          setState(
            () => _error = until == null
                ? l10n.wrongPin
                : l10n.tryAgainIn(
                    until.difference(DateTime.now()).inSeconds + 1,
                  ),
          );
          return;
        }
        if (widget.mode == PinSetupMode.disable) {
          await lock.disable();
          _done(l10n.appLockOff);
          return;
        }
        setState(() {
          _step = _Step.choose;
          _error = null;
        });
      case _Step.choose:
        setState(() {
          _chosen = pin;
          _step = _Step.confirm;
          _error = null;
        });
      case _Step.confirm:
        if (pin != _chosen) {
          setState(() {
            _chosen = null;
            _step = _Step.choose;
            _error = l10n.pinsDontMatch;
          });
          return;
        }
        await lock.setPin(pin);
        _done(
          widget.mode == PinSetupMode.enable ? l10n.appLockOn : l10n.pinChanged,
        );
    }
  }

  void _done(String message) {
    toastification.show(
      type: ToastificationType.success,
      style: ToastificationStyle.fillColored,
      title: Text(message),
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.bottomRight,
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.appLock,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: PinPad(
              // A new pad for each step: the dots start empty.
              key: ValueKey(_step),
              title: _title(),
              message: _error,
              isError: _error != null,
              onCompleted: _onPin,
            ),
          ),
        ),
      ),
    );
  }
}
