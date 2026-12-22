import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';

/// Amount + note of a repayment; at most what is left.
class RepaymentSheet extends StatefulWidget {
  const RepaymentSheet({super.key, required this.progress});

  final DebtProgress progress;

  @override
  State<RepaymentSheet> createState() => _RepaymentSheetState();
}

class _RepaymentSheetState extends State<RepaymentSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _confirm() {
    final l10n = context.l10n;
    final amount = double.tryParse(_amount.text.replaceAll(',', '.'));
    final error = amount == null || amount < 0.01
        ? l10n.errorAmountMin
        : amount > widget.progress.remaining + 0.001
        ? l10n.errorRepayTooMuch
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop((amount: amount!, note: _note.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            l10n.recordRepayment,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: widget.progress.remaining.toStringAsFixed(2),
              suffixText: widget.progress.debt.currency.code,
              errorText: _error,
            ),
            onSubmitted: (_) => _confirm(),
          ),
          TextField(
            controller: _note,
            decoration: InputDecoration(hintText: l10n.addNoteHint),
          ),
          FilledButton(onPressed: _confirm, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
