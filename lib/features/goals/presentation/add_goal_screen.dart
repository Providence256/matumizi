import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/primary_button.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen_args.dart';
import 'package:expense_tracker/features/goals/data/goals_repository.dart';
import 'package:expense_tracker/features/goals/domain/savings_goal.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/currency_amount_field.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';
import 'package:uuid/uuid.dart';

/// Creates a goal, or edits [goal].
class AddGoalScreen extends ConsumerStatefulWidget {
  const AddGoalScreen({super.key, this.goal});

  final SavingsGoal? goal;

  static const palette = [
    AppColors.primaryColor,
    AppColors.secondaryColor,
    Color(0xFF2E7D32),
    Color(0xFF1565C0),
    Color(0xFF00897B),
    Color(0xFFF9A825),
    Color(0xFFD81B60),
    Color(0xFF6D4C41),
  ];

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

    final goal =
        widget.goal?.copyWith(
          name: name,
          target: target,
          currency: _currency,
          deadline: () => _deadline,
          color: _color,
        ) ??
        SavingsGoal(
          id: const Uuid().v4(),
          name: name,
          target: target!,
          currency: _currency,
          deadline: _deadline,
          color: _color,
          createdAt: DateTime.now(),
        );
    await ref.read(goalsRepositoryProvider).saveGoal(goal);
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
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime(now.year + 1, now.month, now.day),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 50),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  @override
  Widget build(BuildContext context) {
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
            onChanged: (_) {},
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.noDeadline),
                selected: _deadline == null,
                onSelected: (_) => setState(() => _deadline = null),
              ),
              ActionChip(
                avatar: const Icon(Iconsax.calendar_1, size: 16),
                label: Text(
                  _deadline == null
                      ? l10n.selectDate
                      : DateFormat.yMMMd().format(_deadline!),
                ),
                onPressed: _pickDeadline,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.color, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final color in AddGoalScreen.palette)
                GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 3,
                        color: color == _color
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.goalVirtualHint,
            style: textTheme.titleSmall!.copyWith(color: Colors.grey),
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
