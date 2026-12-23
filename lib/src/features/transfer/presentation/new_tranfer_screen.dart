import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/features/account/presentation/converted_amount_providers.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/account_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/amount_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/comment_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/date_picker_section.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_form_controller.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_save_notifier.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';

class NewTransferScreen extends ConsumerStatefulWidget {
  const NewTransferScreen({super.key, this.transfer});

  final Transfer? transfer;

  @override
  ConsumerState<NewTransferScreen> createState() => _NewTransferScreenState();
}

class _NewTransferScreenState extends ConsumerState<NewTransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();

  late TextEditingController _amountController;
  late TextEditingController _referenceAmountController;

  bool get _isEditing => widget.transfer != null;

  /// While editing, the received amount keeps its recorded value until the
  /// user changes the amount or an account (see AmountSection).
  bool _amountTouched = false;

  void _touchAmount() {
    if (!_amountTouched) setState(() => _amountTouched = true);
  }

  TransferFormController get _formNotifier =>
      ref.read(transferFormProvider(widget.transfer).notifier);

  @override
  void initState() {
    super.initState();

    _amountController = TextEditingController();
    _referenceAmountController = TextEditingController();

    if (_isEditing) {
      final transfer = widget.transfer!;
      _commentController.text = transfer.comment ?? '';
      _amountController.text = transfer.amountFrom.toString();
      _referenceAmountController.text = transfer.amountTo.toString();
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
    ref.listen(transferSaveProvider, (_, next) {
      next.showToastOnError(context);
      next.whenOrNull(
        data: (_) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.fillColored,
            title: Text(
              _isEditing
                  ? context.l10n.transferUpdated
                  : context.l10n.transferAdded,
            ),
            autoCloseDuration: const Duration(seconds: 5),
            alignment: Alignment.bottomRight,
          );
          _formNotifier.reset();
          context.pop();
        },
      );
    });

    final formData = ref.watch(transferFormProvider(widget.transfer));
    final convertedAmount = ref.watch(
      transferConvertedAmountProvider(widget.transfer),
    );
    final saveState = ref.watch(transferSaveProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          _isEditing ? context.l10n.editTransfer : context.l10n.newTransfer,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 10,
            children: [
              AccountSection(
                text: context.l10n.transferFrom,
                selectedAccount: formData.transferFrom,
                excludedAccount: formData.transferTo,
                onAccountSelected: (account) {
                  _touchAmount();
                  _formNotifier.updateTransferFrom(account);
                },
              ),
              // Swaps "from" and "to" in one tap.
              Center(
                child: IconButton.filledTonal(
                  tooltip: context.l10n.swapAccounts,
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.12),
                    foregroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: () {
                    final from = formData.transferFrom;
                    _touchAmount();
                    _formNotifier
                      ..updateTransferFrom(formData.transferTo)
                      ..updateTransferTo(from);
                    // The change is only visible: say it to screen readers.
                    SemanticsService.sendAnnouncement(
                      View.of(context),
                      context.l10n.accountsSwapped,
                      Directionality.of(context),
                    );
                  },
                  icon: const Icon(Iconsax.arrow_swap),
                ),
              ),
              AccountSection(
                text: context.l10n.transferTo,
                selectedAccount: formData.transferTo,
                excludedAccount: formData.transferFrom,
                onAccountSelected: (account) {
                  _touchAmount();
                  _formNotifier.updateTransferTo(account);
                },
              ),
              AmountSection(
                amountController: _amountController,
                referenceAmountController: _referenceAmountController,
                currency: formData.transferFrom?.currency,
                accountCurrency: formData.transferTo?.currency,
                needsConversion: formData.isCurrencyDifferent,
                referenceAmount: convertedAmount,
                autoFillReference: !_isEditing || _amountTouched,
                ratesDate: formData.transferTo == null
                    ? null
                    : ref.watch(
                        staleRatesDateProvider(
                          formData.transferTo!.currency.code,
                        ),
                      ),
                onAmountChanged: (amount) {
                  _touchAmount();
                  _formNotifier.updateAmountFrom(amount);
                },
                onReferenceAmountChanged: (refAmount) =>
                    _formNotifier.updateAmountTo(refAmount),
              ),
              DatePickerSection(
                selectedDate: formData.date,
                onDateSelected: (date) => _formNotifier.updateDate(date!),
              ),
              CommentSection(
                controller: _commentController,
                onChanged: (value) => _formNotifier.updateComment(value),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  isLoading: saveState.isLoading,
                  text: _isEditing
                      ? context.l10n.saveChanges
                      : context.l10n.addTransfer,
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      ref
                          .read(transferSaveProvider.notifier)
                          .createTransfer(formData);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
