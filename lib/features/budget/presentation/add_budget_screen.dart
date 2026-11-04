import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/primary_button.dart';
import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/features/budget/presentation/budget_providers.dart';
import 'package:expense_tracker/features/budget/presentation/widgets/budget_category_picker.dart';
import 'package:expense_tracker/features/budget/presentation/widgets/budget_period_chips.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen_args.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/currency_amount_field.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';

class AddBudgetScreen extends ConsumerStatefulWidget {
  const AddBudgetScreen({super.key, this.budget});

  /// The budget to edit, or null to create one.
  final Budget? budget;

  @override
  ConsumerState<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends ConsumerState<AddBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  bool get _isEditing => widget.budget != null;
  BudgetFormController get _formNotifier =>
      ref.read(budgetFormProvider(widget.budget).notifier);

  @override
  void initState() {
    super.initState();
    final budget = widget.budget;
    if (budget != null) {
      _nameController.text = budget.name;
      _amountController.text = budget.amount.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _showToast(String message, ToastificationType type) {
    toastification.show(
      type: type,
      style: ToastificationStyle.fillColored,
      title: Text(message),
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.bottomRight,
    );
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: context.l10n.deleteBudget,
        subTitle: context.l10n.deleteBudgetMessage(widget.budget!.name),
        icon: Iconsax.trash,
        actionTitle: context.l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;

    await ref.read(budgetSaveProvider.notifier).delete(widget.budget!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(budgetSaveProvider, (_, next) {
      next.whenOrNull(
        data: (_) {
          _showToast(
            _isEditing
                ? context.l10n.budgetUpdated
                : context.l10n.budgetCreated,
            ToastificationType.success,
          );
          context.pop();
        },
        error: (error, _) => _showToast(
          errorMessage(error, context.l10n),
          ToastificationType.error,
        ),
      );
    });

    final formData = ref.watch(budgetFormProvider(widget.budget));
    final saveState = ref.watch(budgetSaveProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          _isEditing ? context.l10n.editBudget : context.l10n.newBudget,
          style: textTheme.headlineSmall,
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: context.l10n.deleteBudget,
              style: IconButton.styleFrom(
                backgroundColor: Colors.red.withValues(alpha: 0.08),
              ),
              onPressed: _confirmDelete,
              icon: const Icon(Iconsax.trash, color: Colors.red),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text(context.l10n.name, style: textTheme.titleMedium),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: context.l10n.budgetNameHint,
                ),
                onChanged: _formNotifier.updateName,
              ),
              const SizedBox(height: 6),
              Text(context.l10n.budgetLimit, style: textTheme.titleMedium),
              CurrencyAmountField(
                controller: _amountController,
                currency: formData.currency?.code ?? '',
                onChanged: (value) =>
                    _formNotifier.updateAmount(double.tryParse(value)),
                onCurrencyTap: () => context.pushNamed(
                  AppRoute.currency.name,
                  extra: CurrencyScreenArgs(
                    mode: CurrencyScreenMode.budget,
                    selectedCurrency: formData.currency,
                    onSelect: _formNotifier.updateCurrency,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(context.l10n.budgetRenews, style: textTheme.titleMedium),
              BudgetPeriodChips(
                selected: formData.period,
                onChanged: _formNotifier.updatePeriod,
              ),
              const SizedBox(height: 6),
              Text(context.l10n.budgetCounts, style: textTheme.titleMedium),
              BudgetCategoryPicker(
                selectedIds: formData.categoryIds,
                onToggle: _formNotifier.toggleCategory,
                onSelectAll: _formNotifier.selectAllExpenses,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: PrimaryButton(
            isLoading: saveState.isLoading,
            text: _isEditing
                ? context.l10n.saveChanges
                : context.l10n.createBudget,
            onPressed: () =>
                ref.read(budgetSaveProvider.notifier).save(formData),
          ),
        ),
      ),
    );
  }
}
