import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/menu_group.dart';
import 'package:matumizi/src/features/analytics/presentation/usage_statistics_tile.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen_args.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/lock/domain/pin.dart';
import 'package:matumizi/src/features/lock/presentation/pin_setup_screen.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/menu_title.dart';
import 'package:matumizi/src/features/settings/application/notification_settings_controller.dart';
import 'package:matumizi/src/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/backup/presentation/export_data_tile.dart';
import 'package:matumizi/src/features/backup/presentation/restore_data_tile.dart';
import 'package:matumizi/src/features/notifications/presentation/notifications_off_banner.dart';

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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            MenuGroup(
              children: [
                MenuTile(
                  icon: Iconsax.moon,
                  iconColor: context.menuIcons.appearance,
                  title: l10n.appearance,
                  onTap: () => context.pushNamed(AppRoute.appearance.name),
                ),
                MenuTile(
                  icon: Iconsax.dollar_circle,
                  iconColor: context.menuIcons.currency,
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
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Notifications refused: these settings would do nothing.
                const NotificationsOffBanner(
                  padding: EdgeInsets.only(bottom: 16),
                ),
                MenuGroup(
                  title: l10n.notifications,
                  children: [
                    MenuTile(
                      icon: Iconsax.warning_2,
                      iconColor: context.menuIcons.budgetAlerts,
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
                      iconColor: context.menuIcons.weeklyRecap,
                      title: l10n.weeklyRecap,
                      onTap: () => ref
                          .read(notificationSettingsProvider.notifier)
                          .setWeeklySummary(
                            !notificationSettings.weeklySummary,
                          ),
                      trailing: Switch(
                        value: notificationSettings.weeklySummary,
                        onChanged: ref
                            .read(notificationSettingsProvider.notifier)
                            .setWeeklySummary,
                      ),
                    ),
                    MenuTile(
                      icon: Iconsax.receipt_2,
                      iconColor: context.menuIcons.paymentReminders,
                      title: l10n.paymentReminders,
                      onTap: () => ref
                          .read(notificationSettingsProvider.notifier)
                          .setPaymentReminders(
                            !notificationSettings.paymentReminders,
                          ),
                      trailing: Switch(
                        value: notificationSettings.paymentReminders,
                        onChanged: ref
                            .read(notificationSettingsProvider.notifier)
                            .setPaymentReminders,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const _SecuritySection(),
            MenuGroup(
              title: l10n.privacySection,
              children: const [UsageStatisticsTile()],
            ),
            MenuGroup(
              title: l10n.accountSection,
              children: [
                const ExportDataTile(),
                const RestoreDataTile(),
                MenuTile(
                  icon: Iconsax.profile_delete,
                  iconColor: context.menuIcons.deleteAccount,
                  title: l10n.deleteMyAccount,
                  destructive: true,
                  onTap: () => showDialog<void>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const DeleteAccountDialog(),
                  ),
                ),
              ],
            ),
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

    return MenuGroup(
      title: l10n.security,
      children: [
        MenuTile(
          icon: Iconsax.lock_1,
          iconColor: context.menuIcons.appLock,
          title: l10n.appLock,
          onTap: toggleLock,
          trailing: Switch(value: lock.enabled, onChanged: (_) => toggleLock()),
        ),
        if (lock.enabled) ...[
          MenuTile(
            icon: Iconsax.password_check,
            iconColor: context.menuIcons.changePin,
            title: l10n.changePin,
            onTap: () => context.pushNamed(
              AppRoute.pinSetup.name,
              extra: PinSetupMode.change,
            ),
          ),
          if (biometricsAvailable)
            MenuTile(
              icon: Icons.fingerprint,
              iconColor: context.menuIcons.biometrics,
              title: l10n.unlockWithBiometrics,
              onTap: () => controller.setBiometrics(!lock.biometrics),
              trailing: Switch(
                value: lock.biometrics,
                onChanged: controller.setBiometrics,
              ),
            ),
          MenuTile(
            icon: Iconsax.timer_1,
            iconColor: context.menuIcons.lockDelay,
            title: l10n.lockAfter,
            onTap: () => _pickDelay(context, ref, lock.delay),
            trailing: Text(
              lock.delay.label(l10n),
              style: Theme.of(
                context,
              ).textTheme.titleSmall!.copyWith(color: context.palette.neutral),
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
      // In front of the bottom navigation bar, not inside the tab.
      useRootNavigator: true,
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
