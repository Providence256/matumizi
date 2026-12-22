import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_card_carousel.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_bank_card.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/features/account/presentation/account_form_controller.dart';
import 'package:matumizi/src/features/account/presentation/account_save_provider.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_color_widget.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_icon_widget.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen_args.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/currency_amount_field.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';

class AddAccountScreen extends ConsumerStatefulWidget {
  const AddAccountScreen({super.key, this.account});

  final Account? account;

  @override
  ConsumerState<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends ConsumerState<AddAccountScreen> {
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool get _isEditing => widget.account != null;
  AccountFormController get _formNotifier =>
      ref.read(accountFormProvider(widget.account).notifier);

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      final acc = widget.account!;
      _nameController.text = acc.name;
      _amountController.text = acc.balance.toString();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onAmountChange(String value) {
    final amount = double.tryParse(value);
    _formNotifier.updateAmount(amount);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(accountSaveProvider, (prev, next) {
      next.showToastOnError(context);
      next.whenOrNull(
        data: (_) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.fillColored,
            title: Text(
              _isEditing
                  ? context.l10n.accountUpdated
                  : context.l10n.accountAdded,
            ),
            autoCloseDuration: const Duration(seconds: 5),
            alignment: Alignment.bottomRight,
          );
          _formNotifier.reset();
          context.pop();
        },
      );
    });

    final saveState = ref.watch(accountSaveProvider);
    final formData = ref.watch(accountFormProvider(widget.account));
    final defaultCurr = ref.watch(defaultCurrencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          _isEditing ? context.l10n.editAccount : context.l10n.addNewAccount,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: _isEditing && !widget.account!.isDefault
            ? [
                IconButton(
                  tooltip: context.l10n.deleteAccount,
                  style: IconButton.styleFrom(
                    backgroundColor: context.palette.dangerTint,
                    foregroundColor: context.palette.danger,
                  ),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => CustomAlertDialog(
                        title: context.l10n.deleteAccount,
                        subTitle: context.l10n.deleteAccountMessage(
                          widget.account?.name ?? '',
                        ),
                        icon: Iconsax.trash,
                        actionTitle: context.l10n.delete,
                        onPressed: () => context.pop(true),
                      ),
                    );

                    if (confirm == true) {
                      await ref
                          .read(accountSaveProvider.notifier)
                          .deleteAccount(widget.account!);
                      if (context.mounted) {
                        context.pop();
                      }
                    }
                  },
                  icon: Icon(Iconsax.trash, color: context.palette.danger),
                ),
              ]
            : [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              // The card as it will look, updated while choosing.
              SizedBox(
                height: AccountCardCarousel.height,
                child: AccountBankCard(
                  account: Account(
                    id: formData.id ?? 'preview',
                    name: (formData.name?.trim().isNotEmpty ?? false)
                        ? formData.name!.trim()
                        : context.l10n.accountName,
                    currency: formData.currency ?? defaultCurr,
                    balance: formData.balance,
                    iconName:
                        formData.iconName ?? AppAssets.allAccountIcons.first,
                    iconColor:
                        formData.iconColor ??
                        Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.amount,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              CurrencyAmountField(
                controller: _amountController,
                currency: formData.currency?.code ?? defaultCurr.code,
                onChanged: (value) => _onAmountChange(value),
                isEnabled: _isEditing,
                onCurrencyTap: _isEditing
                    ? null
                    : () {
                        context.pushNamed(
                          AppRoute.currency.name,
                          extra: CurrencyScreenArgs(
                            mode: CurrencyScreenMode.account,
                            selectedCurrency: ref
                                .read(accountFormProvider(widget.account))
                                .currency,
                            onSelect: (currency) =>
                                _formNotifier.updateCurrency(currency),
                          ),
                        );
                      },
              ),
              Text(
                context.l10n.accountName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextField(
                textInputAction: TextInputAction.next,
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: context.l10n.accountName,
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                ),
                onChanged: (value) => _formNotifier.updateAccountName(value),
              ),
              AccountIconWidget(
                selectedIcon: formData.iconName,
                selectedColor: formData.iconColor,
                onSelectedIcon: (value) => _formNotifier.updateIcon(value),
              ),
              AccountColorWidget(
                selectedColor: formData.iconColor,
                onSelectedColor: (value) => _formNotifier.updateColor(value),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
        child: PrimaryButton(
          isLoading: saveState.isLoading,
          text: _isEditing ? context.l10n.saveChanges : context.l10n.addAccount,
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              ref.read(accountSaveProvider.notifier).addOrEditAccount(formData);
            }
          },
        ),
      ),
    );
  }
}
