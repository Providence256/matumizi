import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Cancel + confirm buttons of a dialog. Side by side when both labels fit
/// on one line; otherwise stacked, full width, confirm first. A long label
/// ("Supprimer définitivement", large text setting) is never cut in the
/// middle of a word.
class DialogActions extends StatelessWidget {
  const DialogActions({
    super.key,
    required this.cancelLabel,
    required this.onCancel,
    required this.confirmLabel,
    required this.onConfirm,
    this.confirmColor,
    this.confirmChild,
  });

  final String cancelLabel;
  final VoidCallback? onCancel;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final Color? confirmColor;

  /// Replaces the confirm label, e.g. with a progress indicator.
  final Widget? confirmChild;

  static const _spacing = 10.0;

  /// Horizontal padding of the buttons (16 on each side).
  static const _buttonPadding = 32.0;

  bool _fitsOnOneLine(BuildContext context, String label, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final fits = painter.width <= width - _buttonPadding;
    painter.dispose();
    return fits;
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    // Room for a label on two lines ("Supprimer / définitivement").
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    final cancel = OutlinedButton(
      style: OutlinedButton.styleFrom(padding: padding),
      onPressed: onCancel,
      child: Text(cancelLabel, textAlign: TextAlign.center, style: labelStyle),
    );
    final confirm = FilledButton(
      onPressed: onConfirm,
      style: FilledButton.styleFrom(
        padding: padding,
        backgroundColor:
            confirmColor ?? Theme.of(context).colorScheme.secondary,
      ),
      child:
          confirmChild ??
          Text(
            confirmLabel,
            textAlign: TextAlign.center,
            style: labelStyle?.copyWith(color: context.palette.onAccent),
          ),
    );

    // Not a LayoutBuilder: AlertDialog measures its actions beforehand
    // (intrinsic width), which a LayoutBuilder can't answer. A dialog is the
    // screen minus its 40 px margins (at most 560), minus 24 px padding.
    final screen = MediaQuery.sizeOf(context).width;
    final width = (screen - 80).clamp(0.0, 560.0) - 48;
    final half = (width - _spacing) / 2;
    final sideBySide =
        _fitsOnOneLine(context, cancelLabel, half) &&
        _fitsOnOneLine(context, confirmLabel, half);

    if (sideBySide) {
      return Row(
        spacing: _spacing,
        children: [
          Expanded(child: cancel),
          Expanded(child: confirm),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [confirm, cancel],
    );
  }
}
