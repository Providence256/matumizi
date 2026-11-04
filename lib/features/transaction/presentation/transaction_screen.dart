import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/primary_button.dart';
import 'package:expense_tracker/core/storage/attachment_storage.dart';
import 'package:expense_tracker/features/account/data/account_repository.dart';
import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen_args.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/features/recurring/presentation/widgets/repeat_section.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_controller.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_save_notifier.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/account_section.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/amount_section.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/category_section.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/comment_section.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/date_picker_section.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/image_section.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/transaction_type_selector.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/transaction_state.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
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
      account: ref
          .read(accountsRepositoryProvider)
          .getById(transaction.accountId),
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
      HapticFeedback.mediumImpact();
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
      next.when(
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
        error: (error, _) {
          _showToast(
            errorMessage(error, context.l10n),
            ToastificationType.error,
          );
        },
        loading: () {},
      );
    });

    final saveState = ref.watch(transactionSaveProvider);
    final formData = ref.watch(transactionsFormProvider);
    final needsConversion = ref.watch(isCurrencyConversionProvider);
    final convertedAmount = ref.watch(convertedAmountProvider);
    final attachmentStorage = ref.watch(attachmentStorageProvider);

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
                backgroundColor: Colors.red.withValues(alpha: 0.08),
              ),
              onPressed: _confirmDelete,
              icon: const Icon(Iconsax.trash, color: Colors.red),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.transactionType,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TransactionTypeSelector(
                value: formData.transactionType,
                onChanged: (type) => ref
                    .read(transactionsFormProvider.notifier)
                    .updateTransactionType(type),
              ),
              AmountSection(
                amountController: _amountController,
                referenceAmountController: _referenceAmountController,
                currency: formData.currency,
                accountCurrency: formData.account?.currency,
                needsConversion: needsConversion,
                referenceAmount: convertedAmount,
                autoFillReference: !_isEditing || _amountTouched,
                onCurrencyTap: () => context.pushNamed(
                  AppRoute.currency.name,
                  extra: CurrencyScreenArgs(
                    mode: CurrencyScreenMode.transaction,
                    selectedCurrency: formData.currency,
                    onSelect: (currency) {
                      _touchAmount();
                      ref
                          .read(transactionsFormProvider.notifier)
                          .updateCurrency(currency);
                    },
                  ),
                ),
                onAmountChanged: (amount) {
                  _touchAmount();
                  ref
                      .read(transactionsFormProvider.notifier)
                      .updateAmount(amount);
                },
                onReferenceAmountChanged: (refAmount) => ref
                    .read(transactionsFormProvider.notifier)
                    .updateReferenceAmount(refAmount),
              ),
              AccountSection(
                selectedAccount: formData.account,
                onAccountSelected: (account) {
                  _touchAmount();
                  ref.read(transactionsFormProvider.notifier)
                    ..updateAccount(account)
                    ..updateCurrency(account.currency);
                },
              ),
              CategorySection(
                category: formData.category,
                type: formData.transactionType,
              ),
              DatePickerSection(
                selectedDate: formData.date,
                onDateSelected: (date) => ref
                    .read(transactionsFormProvider.notifier)
                    .updateDate(date!),
              ),
              // Only when creating: an existing transaction is one date.
              if (!_isEditing)
                RepeatSection(
                  selected: formData.repeat,
                  onChanged: ref
                      .read(transactionsFormProvider.notifier)
                      .updateRepeat,
                ),
              CommentSection(
                controller: _commentController,
                onChanged: (value) => ref
                    .read(transactionsFormProvider.notifier)
                    .updateComment(value),
              ),
              ImagesSection(
                images: formData.imagePaths
                    .map(attachmentStorage.resolve)
                    .toList(),
                // Copy out of the picker's temporary folder before keeping
                // the path, otherwise the OS may delete the file later.
                onImageAdded: (path) async {
                  final stored = await attachmentStorage.import(path);
                  ref.read(transactionsFormProvider.notifier).addImage(stored);
                },
                onImageRemoved: (index) {
                  final path = formData.imagePaths[index];
                  // An image of the transaction being edited is only
                  // deleted on save, in case the edit is cancelled.
                  if (!(widget.transaction?.images.contains(path) ?? false)) {
                    attachmentStorage.delete(path);
                  }
                  ref
                      .read(transactionsFormProvider.notifier)
                      .removeImage(index);
                },
              ),
            ],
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
