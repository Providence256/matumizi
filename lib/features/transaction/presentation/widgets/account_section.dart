import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

class AccountSection extends StatelessWidget {
  const AccountSection({
    super.key,
    this.text,
    this.selectedAccount,
    this.excludedAccount,
    required this.onAccountSelected,
  });

  /// Defaults to "Account".
  final String? text;
  final Account? selectedAccount;
  final Account? excludedAccount;
  final ValueChanged<Account> onAccountSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          text ?? context.l10n.account,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            // Otherwise the amount field gets the focus back on close and
            // its keyboard hides the Save button.
            FocusManager.instance.primaryFocus?.unfocus();
            _showAccountPicker(context);
          },
          child: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).dividerColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedAccount?.name ?? context.l10n.selectAccount,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    color: selectedAccount == null
                        ? Theme.of(context).hintColor
                        : Theme.of(context).colorScheme.primary,
                  ),
                ),

                Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showAccountPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AccountPickerDialog(
        selectedAccount: selectedAccount,
        excludedAccount: excludedAccount,
        onAccountSelected: onAccountSelected,
      ),
    );
  }
}

class AccountPickerDialog extends ConsumerWidget {
  const AccountPickerDialog({
    super.key,
    this.selectedAccount,
    this.excludedAccount,
    required this.onAccountSelected,
  });

  final Account? selectedAccount;
  final Account? excludedAccount;
  final ValueChanged<Account> onAccountSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataStore = ref.watch(dataStoreProvider);
    return AlertDialog(
      title: Text(
        context.l10n.selectAccount,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      content: ValueListenableBuilder(
        valueListenable: dataStore.accountListenable(),
        builder: (_, Box<Account> box, _) {
          final accounts = box.values
              .where((account) => account != excludedAccount)
              .toList();
          return SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                final account = accounts[index];
                return RadioGroup(
                  groupValue: selectedAccount,
                  onChanged: (Account? value) => {
                    onAccountSelected(account),
                    context.pop(),
                  },
                  child: RadioListTile(
                    title: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Container(
                          padding: EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: account.iconColor.readable(context),
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset(
                            height: 20,
                            account.iconName,
                            colorFilter: ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              account.name,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              MoneyFormat.format(
                                account.balance,
                                account.currency,
                              ),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                    value: account,
                  ),
                );
              },
            ),
          );
        },
      ),
      actions: [
        OutlinedButton(
          onPressed: () => context.pop(),
          child: Text(context.l10n.cancel),
        ),
      ],
    );
  }
}
