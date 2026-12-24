import 'package:clock/clock.dart';
import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/features/goals/presentation/goal_controller.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen_args.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/goals/presentation/widgets/goal_deadline_picker.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/currency_amount_field.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

/// Creates a goal, or edits [goal].
class AddGoalScreen extends ConsumerStatefulWidget {
  const AddGoalScreen({super.key, this.goal});

  final SavingsGoal? goal;

  /// The colours a goal can take: user data, not theme.
  static const palette = AppColors.goalColors;

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  late final _name = TextEditingController(text: widget.goal?.name ?? '');
  late final _target = TextEditingController(
    text: widget.goal?.target.toStringAsFixed(2) ?? '',
  );
  late Currency _currency =
      widget.goal?.currency ?? ref.read(defaultCurrencyProvider);
  late DateTime? _deadline = widget.goal?.deadline;
  late Color _color = widget.goal?.color ?? AddGoalScreen.palette.first;
  String? _nameError;
  String? _targetError;

  bool get _isEditing => widget.goal != null;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    final target = double.tryParse(_target.text.replaceAll(',', '.'));
    setState(() {
      _nameError = name.isEmpty ? l10n.errorNameRequired : null;
      _targetError = target == null || target < 0.01
          ? l10n.errorAmountMin
          : target > 100000000
          ? l10n.errorAmountMax
          : null;
    });
    if (_nameError != null || _targetError != null) return;

    final saved = await ref
        .read(goalControllerProvider.notifier)
        .saveGoal(
          existing: widget.goal,
          name: name,
          target: target!,
          currency: _currency,
          deadline: _deadline,
          color: _color,
        );
    if (!saved) return;
    toastification.show(
      type: ToastificationType.success,
      style: ToastificationStyle.fillColored,
      title: Text(l10n.goalSaved),
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.bottomRight,
    );
    if (mounted) context.pop();
  }

  Future<void> _pickDeadline() async {
    final now = clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime(now.year + 1, now.month, now.day),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 50),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  /// "Épargnez 125 €/mois jusqu'au 31 déc. 2027", once there is a target
  /// and a deadline (counting what an edited goal already has).
  String? _monthlyHint() {
    final deadline = _deadline;
    final target = double.tryParse(_target.text.replaceAll(',', '.'));
    if (deadline == null || target == null || target <= 0) return null;
    final contributions = widget.goal == null
        ? const <GoalContribution>[]
        : ref.watch(goalProvider(widget.goal!.id))?.contributions ?? const [];
    final progress = GoalProgress(
      SavingsGoal(
        id: widget.goal?.id ?? '',
        name: '',
        target: target,
        currency: _currency,
        deadline: deadline,
        color: _color,
        createdAt: clock.now(),
      ),
      contributions,
    );
    final monthly = progress.monthlyNeeded(clock.now());
    if (monthly == null || monthly <= 0) return null;
    return context.l10n.goalMonthly(
      MoneyFormat.format(monthly, _currency),
      DateFormat.yMMMd().format(deadline),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      goalControllerProvider,
      (_, next) => next.showToastOnError(context),
    );
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          _isEditing ? l10n.editGoal : l10n.newGoal,
          style: textTheme.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l10n.name, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.goalNameHint,
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.goalTarget, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          CurrencyAmountField(
            controller: _target,
            currency: _currency.code,
            // Rebuilt for the "save X/month" line under the deadline.
            onChanged: (_) => setState(() {}),
            onCurrencyTap: () => context.pushNamed(
              AppRoute.currency.name,
              extra: CurrencyScreenArgs(
                mode: CurrencyScreenMode.goal,
                selectedCurrency: _currency,
                onSelect: (currency) => setState(() => _currency = currency),
              ),
            ),
          ),
          if (_targetError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _targetError!,
                style: textTheme.titleSmall!.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(l10n.deadline, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          GoalDeadlinePicker(
            deadline: _deadline,
            onChanged: (date) => setState(() => _deadline = date),
            onPickDate: _pickDeadline,
            monthlyHint: _monthlyHint(),
          ),
          const SizedBox(height: 20),
          Text(l10n.color, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final color in AddGoalScreen.palette)
                _ColorDot(
                  color: color,
                  selected: color == _color,
                  onTap: () => setState(() => _color = color),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.goalVirtualHint,
            style: textTheme.titleSmall!.copyWith(
              color: context.palette.neutral,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: PrimaryButton(
            text: _isEditing ? l10n.saveChanges : l10n.createAGoal,
            onPressed: _save,
          ),
        ),
      ),
    );
  }
}

/// A colour to pick: grows a little, gets a ring and a tick when chosen.
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: PressableScale(
        scale: 0.9,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: _duration,
            curve: Curves.easeOut,
            width: 40,
            height: 40,
            padding: EdgeInsets.all(selected ? 3 : 0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 2,
                color: color.withValues(alpha: selected ? 1 : 0),
              ),
            ),
            child: AnimatedScale(
              scale: selected ? 1 : 0.9,
              duration: _duration,
              curve: Curves.easeOutBack,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: _duration,
                  curve: Curves.easeOutBack,
                  child: Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: context.palette.onAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
