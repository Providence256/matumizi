import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/picker_field.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hive/hive.dart';
import 'package:iconsax/iconsax.dart';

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
    final account = selectedAccount;
    final color = account == null
        ? Theme.of(context).colorScheme.primary
        : account.iconColor.readable(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          text ?? context.l10n.account,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        PickerField(
          color: color,
          value: account?.name,
          subtitle: account == null
              ? null
              : MoneyFormat.format(account.balance, account.currency),
          placeholder: context.l10n.selectAccount,
          leading: account == null
              ? const Icon(Iconsax.wallet_3)
              : SvgPicture.asset(
                  account.iconName,
                  height: 20,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            // In front of the bottom navigation bar, not inside the tab.
            useRootNavigator: true,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (_) => AccountPickerSheet(
              selectedAccount: selectedAccount,
              excludedAccount: excludedAccount,
              onAccountSelected: onAccountSelected,
            ),
          ),
        ),
      ],
    );
  }
}

/// The accounts to choose from: icon, name and balance; the current one
/// tinted and ticked. Choosing closes the sheet.
class AccountPickerSheet extends ConsumerWidget {
  const AccountPickerSheet({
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
    final theme = Theme.of(context);

    return SafeArea(
      child: ConstrainedBox(
        // At most most of the screen; a long list scrolls.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text(
                context.l10n.selectAccount,
                style: theme.textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: ValueListenableBuilder(
                valueListenable: dataStore.accountListenable(),
                builder: (_, Box<Account> box, _) {
                  final accounts = box.values
                      .where((account) => account != excludedAccount)
                      .toList();
                  return ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: accounts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final account = accounts[index];
                      return FadeSlideIn(
                        index: index,
                        child: _AccountRow(
                          account: account,
                          selected: account.id == selectedAccount?.id,
                          onTap: () {
                            onAccountSelected(account);
                            Navigator.of(context).pop();
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.account,
    required this.selected,
    required this.onTap,
  });

  final Account account;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final color = account.iconColor.readable(context);
    final fields = theme.inputDecorationTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: PressableScale(
        scale: 0.98,
        child: OutlinedSurface(
          color: selected
              ? context.palette.tint(primary, Tint.chip)
              : fields.fillColor ?? theme.colorScheme.surface,
          radius: 16,
          side: BorderSide(
            color: selected
                ? primary
                : fields.enabledBorder?.borderSide.color ??
                      theme.colorScheme.outline,
            width: selected ? 1.6 : 1,
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SvgPicture.asset(
                      account.iconName,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        context.palette.onAccent,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          account.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            fontWeight: FontWeight.w600,
                            color: selected ? primary : null,
                          ),
                        ),
                        Text(
                          MoneyFormat.format(account.balance, account.currency),
                          style: theme.textTheme.labelLarge!.copyWith(
                            color: context.palette.textSubtle,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutBack,
                    child: Icon(Iconsax.tick_circle5, color: primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
