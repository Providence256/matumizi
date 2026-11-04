import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/features/account/presentation/widgets/account_button_container.dart';
import 'package:expense_tracker/features/account/presentation/widgets/account_container.dart';
import 'package:expense_tracker/features/account/presentation/widgets/total_balance_card.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FadeSlideIn(child: TotalBalanceCard()),

            const SizedBox(height: 24),

            // Action Buttons (top-aligned: a label on 3 lines no longer
            // pushes its icon lower than the other one).
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AccountButtonContainer(
                    title: context.l10n.transferHistory,
                    icon: Icons.history_rounded,
                    color: const Color(0xFF3D7BF5),
                    onTap: () =>
                        context.pushNamed(AppRoute.transferHistory.name),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AccountButtonContainer(
                    title: context.l10n.newTransfer,
                    icon: Icons.swap_horiz_rounded,
                    color: const Color(0xFF1FA463),
                    onTap: () => context.pushNamed(AppRoute.newTransfer.name),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              context.l10n.myAccounts,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Accounts List
            ValueListenableBuilder(
              valueListenable: dataStorage.accountListenable(),
              builder: (_, Box<Account> box, _) {
                final accounts = box.values.toList();

                if (accounts.isEmpty) {
                  return _buildEmptyState(context);
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: accounts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    return FadeSlideIn(
                      index: index + 1,
                      child: AccountContainer(
                        account: account,
                        onTap: () {
                          context.pushNamed(
                            AppRoute.newAccount.name,
                            extra: account,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(AppRoute.newAccount.name),
        icon: const Icon(Icons.add_circle_outline_rounded),
        label: Text(context.l10n.addAccount),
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
