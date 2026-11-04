import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/goals/data/goals_repository.dart';
import 'package:expense_tracker/features/goals/domain/savings_goal.dart';
import 'package:expense_tracker/features/goals/presentation/widgets/goal_card.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

/// One goal: where it stands, add or withdraw money, and the history.
class GoalDetailsScreen extends ConsumerWidget {
  const GoalDetailsScreen({super.key, required this.goalId});

  final String goalId;

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    GoalProgress progress, {
    required bool withdraw,
  }) async {
    final result = await showModalBottomSheet<({double amount, String note})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AmountSheet(progress: progress, withdraw: withdraw),
    );
    if (result == null) return;
    await ref
        .read(goalsRepositoryProvider)
        .addContribution(
          GoalContribution(
            id: const Uuid().v4(),
            goalId: goalId,
            amount: withdraw ? -result.amount : result.amount,
            date: DateTime.now(),
            note: result.note.isEmpty ? null : result.note,
          ),
        );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: l10n.deleteGoal,
        subTitle: l10n.deleteGoalMessage(goal.name),
        icon: Iconsax.trash,
        actionTitle: l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;
    await ref.read(goalsRepositoryProvider).deleteGoal(goal.id);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final progress = ref.watch(goalProvider(goalId));

    // Deleted (here or on another phone) or still loading.
    if (progress == null) {
      return Scaffold(appBar: AppBar(), body: const SkeletonDetails());
    }

    final goal = progress.goal;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name, style: theme.textTheme.headlineSmall),
        actions: [
          IconButton(
            tooltip: l10n.editGoal,
            onPressed: () => context.pushNamed(AppRoute.goal.name, extra: goal),
            icon: const Icon(Iconsax.edit_2),
          ),
          IconButton(
            tooltip: l10n.deleteGoal,
            onPressed: () => _delete(context, ref, goal),
            icon: const Icon(Iconsax.trash, color: Colors.red),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        children: [
          Center(
            child: SizedBox.square(
              dimension: 170,
              // The ring fills and the percentage counts up together.
              child: AnimatedValue(
                value: progress.ratio,
                builder: (context, ratio) => Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 12,
                      color: goal.color,
                      backgroundColor: goal.color.withValues(alpha: 0.15),
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Text(
                        formatPercent(ratio * 100),
                        style: theme.textTheme.headlineMedium!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: goal.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                MoneyFormat.format(progress.saved, goal.currency),
                style: theme.textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              l10n.budgetOfAmount(
                MoneyFormat.format(goal.target, goal.currency),
              ),
              style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            goalStatus(progress, l10n, now),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 20),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: goal.color),
                  onPressed: () =>
                      _move(context, ref, progress, withdraw: false),
                  icon: const Icon(Iconsax.add),
                  label: Text(l10n.addMoney),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: progress.saved > 0
                      ? () => _move(context, ref, progress, withdraw: true)
                      : null,
                  icon: const Icon(Iconsax.minus),
                  label: Text(l10n.withdraw),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(l10n.history, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (progress.contributions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.noContributions,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
              ),
            ),
          for (final c in progress.contributions)
            Dismissible(
              key: ValueKey(c.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) =>
                  ref.read(goalsRepositoryProvider).deleteContribution(c.id),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 16),
                color: Colors.red.shade400,
                child: const Icon(Iconsax.trash, color: Colors.white),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  c.amount >= 0 ? Iconsax.arrow_down : Iconsax.arrow_up_3,
                  color: c.amount >= 0 ? Colors.green : Colors.red,
                ),
                title: Text(c.note ?? DateFormat.yMMMd().format(c.date)),
                subtitle: c.note == null
                    ? null
                    : Text(DateFormat.yMMMd().format(c.date)),
                trailing: Text(
                  '${c.amount >= 0 ? '+' : '-'} ${MoneyFormat.format(c.amount.abs(), goal.currency)}',
                  style: theme.textTheme.titleMedium!.copyWith(
                    color: c.amount >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Amount + note, for a deposit or a withdrawal.
class _AmountSheet extends StatefulWidget {
  const _AmountSheet({required this.progress, required this.withdraw});

  final GoalProgress progress;
  final bool withdraw;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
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
