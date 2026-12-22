import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/account/presentation/converted_amount_providers.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen_args.dart';
import 'package:matumizi/src/features/recurring/presentation/widgets/repeat_section.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_controller.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/account_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/amount_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/category_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/comment_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/date_picker_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/image_section.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_type_selector.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The fields of the transaction form: type, amount, account, category,
/// date, repeat (new transactions only), comment and photos.
class TransactionFormFields extends ConsumerWidget {
  const TransactionFormFields({
    super.key,
    required this.amountController,
    required this.referenceAmountController,
    required this.commentController,
    required this.isEditing,
    required this.originalImages,
    required this.autoFillReference,
    required this.onAmountTouched,
  });

  final TextEditingController amountController;
  final TextEditingController referenceAmountController;
  final TextEditingController commentController;
  final bool isEditing;

  /// The photos of the transaction being edited: only deleted on save, in
  /// case the edit is cancelled.
  final List<String> originalImages;

  /// While editing, the converted amount keeps its recorded value until the
  /// user changes the amount or a currency.
  final bool autoFillReference;
  final VoidCallback onAmountTouched;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formData = ref.watch(transactionsFormProvider);
    final needsConversion = ref.watch(isCurrencyConversionProvider);
    final convertedAmount = ref.watch(convertedAmountProvider);
    final attachmentStorage = ref.watch(attachmentRepositoryProvider);

    return Column(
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
          amountController: amountController,
          referenceAmountController: referenceAmountController,
          currency: formData.currency,
          accountCurrency: formData.account?.currency,
          needsConversion: needsConversion,
          referenceAmount: convertedAmount,
          autoFillReference: autoFillReference,
          ratesDate: formData.account == null
              ? null
              : ref.watch(
                  staleRatesDateProvider(formData.account!.currency.code),
                ),
          onCurrencyTap: () => context.pushNamed(
            AppRoute.currency.name,
            extra: CurrencyScreenArgs(
              mode: CurrencyScreenMode.transaction,
              selectedCurrency: formData.currency,
              onSelect: (currency) {
                onAmountTouched();
                ref
                    .read(transactionsFormProvider.notifier)
                    .updateCurrency(currency);
              },
            ),
          ),
          onAmountChanged: (amount) {
            onAmountTouched();
            ref.read(transactionsFormProvider.notifier).updateAmount(amount);
          },
          onReferenceAmountChanged: (refAmount) => ref
              .read(transactionsFormProvider.notifier)
              .updateReferenceAmount(refAmount),
        ),
        AccountSection(
          selectedAccount: formData.account,
          onAccountSelected: (account) {
            onAmountTouched();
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
          onDateSelected: (date) =>
              ref.read(transactionsFormProvider.notifier).updateDate(date!),
        ),
        // Only when creating: an existing transaction is one date.
        if (!isEditing)
          RepeatSection(
            selected: formData.repeat,
            date: formData.date,
            onChanged: ref.read(transactionsFormProvider.notifier).updateRepeat,
          ),
        CommentSection(
          controller: commentController,
          onChanged: (value) =>
              ref.read(transactionsFormProvider.notifier).updateComment(value),
        ),
        ImagesSection(
          images: formData.imagePaths.map(attachmentStorage.resolve).toList(),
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
            if (!originalImages.contains(path)) {
              attachmentStorage.delete(path);
            }
            ref.read(transactionsFormProvider.notifier).removeImage(index);
          },
        ),
      ],
    );
  }
}
