import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_card_carousel.dart';
import 'package:matumizi/src/features/account/presentation/widgets/accounts_breakdown.dart';
import 'package:matumizi/src/features/account/presentation/widgets/total_balance_card.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:iconsax/iconsax.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataStorage = ref.watch(dataStoreProvider);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.accountsTitle,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FadeSlideIn(child: TotalBalanceCard()),
            const SizedBox(height: 20),

            // Shortcuts, like Home's: round tinted buttons.
            FadeSlideIn(
              index: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _RoundAction(
                    icon: Iconsax.arrow_swap_horizontal,
                    label: context.l10n.accountsActionTransfer,
                    color: context.palette.success,
                    onTap: () => context.pushNamed(AppRoute.newTransfer.name),
                  ),
                  _RoundAction(
                    icon: Iconsax.clock,
                    label: context.l10n.accountsActionHistory,
                    color: context.palette.transfer,
                    onTap: () =>
                        context.pushNamed(AppRoute.transferHistory.name),
                  ),
                  _RoundAction(
                    icon: Iconsax.add,
                    label: context.l10n.accountsActionAdd,
                    color: Theme.of(context).colorScheme.primary,
                    onTap: () => context.pushNamed(AppRoute.newAccount.name),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            ValueListenableBuilder(
              valueListenable: dataStorage.accountListenable(),
              builder: (_, Box<Account> box, _) {
                final accounts = box.values.toList();
                if (accounts.isEmpty) return _buildEmptyState(context);

                void edit(Account account) =>
                    context.pushNamed(AppRoute.newAccount.name, extra: account);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeSlideIn(
                      index: 2,
                      child: Text(
                        context.l10n.myAccounts,
                        style: context.textStyles.sectionTitle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      index: 3,
                      child: AccountCardCarousel(
                        accounts: accounts,
                        onTap: edit,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeSlideIn(
                      index: 4,
                      child: AccountsBreakdown(accounts: accounts, onTap: edit),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 80,
            color: Theme.of(
              context,
            ).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.noAccountsYet,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.noAccountsSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// A round tinted button with its label under it.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
            child: Column(
              spacing: 8,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: context.palette.tint(color, Tint.badge),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                // Large text: smaller than asked rather than "Historiq…".
                WordSafeText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
