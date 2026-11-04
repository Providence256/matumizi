import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen_args.dart';
import 'package:expense_tracker/features/lock/application/app_lock_controller.dart';
import 'package:expense_tracker/features/lock/domain/pin.dart';
import 'package:expense_tracker/features/lock/presentation/pin_setup_screen.dart';
import 'package:expense_tracker/features/profile/presentation/widgets/menu_title.dart';
import 'package:expense_tracker/features/settings/data/notification_settings.dart';
import 'package:expense_tracker/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:expense_tracker/l10n/enum_labels.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notificationSettings = ref.watch(notificationSettingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.settingsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            MenuTile(
              icon: Icons.dark_mode,
              iconColor: Colors.blueGrey.shade700,
              title: l10n.appearance,
              onTap: () => context.pushNamed(AppRoute.appearance.name),
            ),
            MenuTile(
              icon: Icons.currency_franc,
              iconColor: Colors.teal.shade600,
              title: l10n.currency,
              onTap: () => context.pushNamed(
                AppRoute.currency.name,
                extra: CurrencyScreenArgs(
                  mode: CurrencyScreenMode.defaultCurrency,
                  selectedCurrency: ref.read(defaultCurrencyProvider),
                  onSelect: (currency) => ref
                      .read(defaultCurrencyProvider.notifier)
                      .updateDefaultCurrency(currency),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SectionLabel(l10n.notifications),
            MenuTile(
              icon: Iconsax.warning_2,
              iconColor: Colors.orange.shade700,
              title: l10n.budgetAlerts,
              onTap: () => ref
                  .read(notificationSettingsProvider.notifier)
                  .setBudgetAlerts(!notificationSettings.budgetAlerts),
              trailing: Switch(
                value: notificationSettings.budgetAlerts,
                onChanged: ref
                    .read(notificationSettingsProvider.notifier)
                    .setBudgetAlerts,
              ),
            ),
            MenuTile(
              icon: Iconsax.calendar_1,
              iconColor: Colors.indigo.shade400,
              title: l10n.weeklyRecap,
              onTap: () => ref
                  .read(notificationSettingsProvider.notifier)
                  .setWeeklySummary(!notificationSettings.weeklySummary),
              trailing: Switch(
                value: notificationSettings.weeklySummary,
                onChanged: ref
                    .read(notificationSettingsProvider.notifier)
                    .setWeeklySummary,
              ),
            ),
            MenuTile(
              icon: Iconsax.receipt_2,
              iconColor: Colors.pink.shade400,
              title: l10n.paymentReminders,
              onTap: () => ref
                  .read(notificationSettingsProvider.notifier)
                  .setPaymentReminders(!notificationSettings.paymentReminders),
              trailing: Switch(
                value: notificationSettings.paymentReminders,
                onChanged: ref
                    .read(notificationSettingsProvider.notifier)
                    .setPaymentReminders,
              ),
            ),
            const SizedBox(height: 16),
            _SectionLabel(l10n.security),
            const _SecuritySection(),
            const SizedBox(height: 16),
            _SectionLabel(l10n.accountSection),
            MenuTile(
              icon: Iconsax.profile_delete,
              iconColor: Colors.red.shade600,
              title: l10n.deleteMyAccount,
              onTap: () => showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => const DeleteAccountDialog(),
              ),
            ),
            const SizedBox(height: 24),
            // Required by the terms of the free exchange-rate API.
            Text(
              l10n.exchangeRatesAttribution,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// App lock: on/off, PIN, fingerprint, delay. Stays on this phone.
class _SecuritySection extends ConsumerWidget {
  const _SecuritySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lock = ref.watch(appLockProvider);
    final controller = ref.read(appLockProvider.notifier);
    final biometricsAvailable =
        ref.watch(biometricsAvailableProvider).value ?? false;

    void toggleLock() => context.pushNamed(
      AppRoute.pinSetup.name,
      extra: lock.enabled ? PinSetupMode.disable : PinSetupMode.enable,
    );

    return Column(
      children: [
        MenuTile(
          icon: Iconsax.lock_1,
          iconColor: Colors.blueGrey.shade600,
          title: l10n.appLock,
          onTap: toggleLock,
          trailing: Switch(value: lock.enabled, onChanged: (_) => toggleLock()),
        ),
        if (lock.enabled) ...[
          MenuTile(
            icon: Iconsax.password_check,
            iconColor: Colors.cyan.shade700,
            title: l10n.changePin,
            onTap: () => context.pushNamed(
              AppRoute.pinSetup.name,
              extra: PinSetupMode.change,
            ),
          ),
          if (biometricsAvailable)
            MenuTile(
              icon: Icons.fingerprint,
              iconColor: Colors.green.shade600,
              title: l10n.unlockWithBiometrics,
              onTap: () => controller.setBiometrics(!lock.biometrics),
              trailing: Switch(
                value: lock.biometrics,
                onChanged: controller.setBiometrics,
              ),
            ),
          MenuTile(
            icon: Iconsax.timer_1,
            iconColor: Colors.amber.shade800,
            title: l10n.lockAfter,
            onTap: () => _pickDelay(context, ref, lock.delay),
            trailing: Text(
              lock.delay.label(l10n),
              style: Theme.of(
                context,
              ).textTheme.titleSmall!.copyWith(color: Colors.grey),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _pickDelay(
    BuildContext context,
    WidgetRef ref,
    LockDelay current,
  ) async {
    final l10n = context.l10n;
    final delay = await showModalBottomSheet<LockDelay>(
      context: context,
      builder: (context) => SafeArea(
        child: RadioGroup<LockDelay>(
          groupValue: current,
          onChanged: (value) => Navigator.of(context).pop(value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final delay in LockDelay.values)
                RadioListTile<LockDelay>(
                  value: delay,
                  title: Text(delay.label(l10n)),
                ),
            ],
          ),
        ),
      ),
    );
    if (delay != null) await ref.read(appLockProvider.notifier).setDelay(delay);
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.2,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}
