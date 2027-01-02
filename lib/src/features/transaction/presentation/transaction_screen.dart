import 'dart:async';

import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_controller.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_form_fields.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';

class TransactionScreen extends ConsumerStatefulWidget {
  const TransactionScreen({
    super.key,
    this.transaction,
    this.initialRepeat,
    this.initialType,
  });

  /// The transaction to edit, or null to create one.
  final Transaction? transaction;

  /// For a new transaction: "Repeat" already chosen (e.g. monthly, from the
  /// Subscriptions screen).
  final RecurrenceFrequency? initialRepeat;

  /// For a new transaction: expense or income already chosen (Home's quick
  /// actions).
  final TransactionType? initialType;

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends ConsumerState<TransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  late TextEditingController _amountController;
  late TextEditingController _referenceAmountController;

  bool get _isEditing => widget.transaction != null;

  /// While editing, the converted amount keeps its recorded value until the
  /// user changes the amount or a currency (see AmountSection).
  bool _amountTouched = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _referenceAmountController = TextEditingController();

    final transaction = widget.transaction;
    if (transaction == null) {
      final repeat = widget.initialRepeat;
      final type = widget.initialType;
      // Providers can't be modified while the widget tree is building.
      Future.microtask(() {
        final form = ref.read(transactionsFormProvider.notifier);
        if (repeat != null) form.updateRepeat(repeat);
        if (type != null) form.updateTransactionType(type);
      });
      return;
    }

    final data = TransactionFormData.fromTransaction(
      transaction,
      // From the provider: the default account's name in the app's language.
      account: ref.read(accountByIdProvider(transaction.accountId)),
      category: ref
          .read(categoryRepositoryProvider)
          .getAll()
          .where((c) => c.id == transaction.categoryId)
          .firstOrNull,
    );
    _amountController.text = data.amount?.toStringAsFixed(2) ?? '';
    _referenceAmountController.text =
        data.referenceAmount?.toStringAsFixed(2) ?? '';
    _commentController.text = data.comment;
    // Providers can't be modified while the widget tree is building.
    Future.microtask(
      () => ref.read(transactionsFormProvider.notifier).load(data),
    );
  }

  void _touchAmount() {
    if (!_amountTouched) setState(() => _amountTouched = true);
  }

  void _showToast(String message, ToastificationType type) {
    toastification.show(
      type: type,
      style: ToastificationStyle.fillColored,
      title: Text(message),
      autoCloseDuration: const Duration(seconds: 4),
      alignment: Alignment.bottomRight,
    );
  }

  Future<void> _confirmDelete() async {
    // Read before the awaits: the screen may be gone by then.
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: context.l10n.deleteTransaction,
        subTitle: context.l10n.deleteTransactionMessage,
        icon: Iconsax.trash,
        actionTitle: context.l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;

    try {
      await ref
          .read(transactionSaveProvider.notifier)
          .deleteTransaction(widget.transaction!);
      unawaited(HapticFeedback.mediumImpact());
      _showToast(l10n.transactionDeleted, ToastificationType.success);
      if (mounted) context.pop();
    } catch (e) {
      _showToast(errorMessage(e, l10n), ToastificationType.error);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _amountController.dispose();
    _referenceAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(transactionSaveProvider, (_, next) {
      next.showToastOnError(context);
      next.whenOrNull(
        data: (_) {
          HapticFeedback.mediumImpact();
          _showToast(
            _isEditing
                ? context.l10n.transactionUpdated
                : context.l10n.transactionSaved,
            ToastificationType.success,
          );
          ref.read(transactionsFormProvider.notifier).reset();
          context.pop();
        },
      );
    });

    final saveState = ref.watch(transactionSaveProvider);
    final formData = ref.watch(transactionsFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          _isEditing
              ? context.l10n.editTransaction
              : context.l10n.addTransaction,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: context.l10n.deleteTransaction,
              style: IconButton.styleFrom(
                backgroundColor: context.palette.dangerTint,
              ),
              onPressed: _confirmDelete,
              icon: Icon(Iconsax.trash, color: context.palette.danger),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: TransactionFormFields(
            amountController: _amountController,
            referenceAmountController: _referenceAmountController,
            commentController: _commentController,
            isEditing: _isEditing,
            originalImages: widget.transaction?.images ?? const [],
            autoFillReference: !_isEditing || _amountTouched,
            onAmountTouched: _touchAmount,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
        child: PrimaryButton(
          isLoading: saveState.isLoading,
          text: _isEditing
              ? context.l10n.saveChanges
              : context.l10n.saveTransaction,
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              ref
                  .read(transactionSaveProvider.notifier)
                  .saveTransaction(formData);
            }
          },
        ),
      ),
    );
  }
}
