import 'package:expense_tracker/features/lock/domain/pin.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

/// Title, PIN dots, a message line and a number pad. Calls [onCompleted]
/// once [pinLength] digits are typed, then clears itself.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onCompleted,
    this.message,
    this.isError = false,
    this.enabled = true,
    this.extraKey,
  });

  final String title;
  final Future<void> Function(String pin) onCompleted;

  /// Under the dots: an error, or the time left before a new try.
  final String? message;
  final bool isError;
  final bool enabled;

  /// Bottom-left key, e.g. fingerprint.
  final Widget? extraKey;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  bool _busy = false;

  Future<void> _type(String digit) async {
    if (_busy || !widget.enabled || _pin.length >= pinLength) return;
    HapticFeedback.selectionClick();
    setState(() => _pin += digit);
    if (_pin.length < pinLength) return;

    _busy = true;
    try {
      await widget.onCompleted(_pin);
    } finally {
      _busy = false;
      if (mounted) setState(() => _pin = '');
    }
  }

  void _erase() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;

    Widget key(String digit) => _PadKey(
      onTap: widget.enabled ? () => _type(digit) : null,
      child: Text(digit, style: theme.textTheme.headlineMedium),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          label: '${_pin.length} / $pinLength',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 18,
            children: [
              for (var i = 0; i < pinLength; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? color : Colors.transparent,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 40,
          child: Text(
            widget.message ?? '',
            textAlign: TextAlign.center,
            maxLines: 2,
            style: theme.textTheme.titleSmall!.copyWith(
              color: widget.isError ? Colors.red : Colors.grey,
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [for (final digit in row) key(digit)],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PadKey(child: widget.extraKey),
            key('0'),
            _PadKey(
              onTap: _pin.isEmpty ? null : _erase,
              semanticLabel: context.l10n.pinBackspace,
              child: const Icon(Iconsax.arrow_left_1),
            ),
          ],
        ),
      ],
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({this.onTap, this.child, this.semanticLabel});

  final VoidCallback? onTap;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox.square(
        dimension: 72,
        child: child == null
            ? null
            : Semantics(
                button: true,
                label: semanticLabel,
                child: InkResponse(
                  onTap: onTap,
                  radius: 36,
                  child: Center(child: child),
                ),
              ),
      ),
    );
  }
}
