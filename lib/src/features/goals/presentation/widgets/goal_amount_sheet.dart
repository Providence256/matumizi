import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';

/// Amount + note, for a deposit or a withdrawal.
class GoalAmountSheet extends StatefulWidget {
  const GoalAmountSheet({
    super.key,
    required this.progress,
    required this.withdraw,
  });

  final GoalProgress progress;
  final bool withdraw;

  @override
  State<GoalAmountSheet> createState() => _GoalAmountSheetState();
}

class _GoalAmountSheetState extends State<GoalAmountSheet> {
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
        : widget.withdraw && amount > widget.progress.saved
        ? l10n.errorWithdrawTooMuch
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
            widget.withdraw ? l10n.withdraw : l10n.addMoney,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: '0.00',
              suffixText: widget.progress.goal.currency.code,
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
