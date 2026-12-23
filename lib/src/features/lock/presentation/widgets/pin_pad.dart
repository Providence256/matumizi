import 'dart:async';

import 'package:matumizi/src/features/lock/domain/pin.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
    unawaited(HapticFeedback.selectionClick());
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
      filled: true,
      onTap: widget.enabled ? () => _type(digit) : null,
      child: Text(
        digit,
        style: theme.textTheme.headlineSmall!.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final dotColor = widget.isError ? context.palette.error : color;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          label: context.l10n.pinProgress(_pin.length, pinLength),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 18,
            children: [
              // Filled with a little pop as each digit is typed; red on
              // a wrong PIN.
              for (var i = 0; i < pinLength; i++)
                AnimatedScale(
                  scale: i < _pin.length ? 1.15 : 1,
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length
                          ? dotColor
                          : dotColor.withValues(alpha: 0.15),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 40,
          // A wrong PIN or the wait before a new try: read out as it shows.
          child: Semantics(
            liveRegion: widget.message != null,
            child: Text(
              widget.message ?? '',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: theme.textTheme.titleSmall!.copyWith(
                color: widget.isError
                    ? context.palette.error
                    : context.palette.neutral,
              ),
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
              child: const Icon(Iconsax.arrow_left_2, size: 26),
            ),
          ],
        ),
      ],
    );
  }
}

/// A round key; [filled] for the digits, a soft disc behind them.
class _PadKey extends StatelessWidget {
  const _PadKey({
    this.onTap,
    this.child,
    this.semanticLabel,
    this.filled = false,
  });

  final VoidCallback? onTap;
  final Widget? child;
  final String? semanticLabel;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SizedBox.square(
        dimension: 72,
        child: child == null
            ? null
            : Semantics(
                button: true,
                label: semanticLabel,
                child: Material(
                  shape: const CircleBorder(),
                  color: context.palette.control.withValues(
                    alpha: filled ? null : 0,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: Center(child: child),
                  ),
                ),
              ),
      ),
    );
  }
}
