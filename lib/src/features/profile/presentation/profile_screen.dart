import 'package:matumizi/src/common_widgets/ui_id.dart';
import 'package:matumizi/src/constants/ui_ids.dart';
import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/menu_group.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_controller.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/menu_title.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/profile_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authControllerProvider);
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        // Scrolls on small phones: the header plus the menus don't fit.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              const FadeSlideIn(child: ProfileHeader()),
              FadeSlideIn(
                index: 1,
                child: MenuGroup(
                  title: l10n.profileMoneySection,
                  children: [
                    UiId(
                      UiIds.profileAccounts,
                      child: MenuTile(
                        icon: Iconsax.wallet_3,
                        iconColor: context.menuIcons.accounts,
                        title: l10n.accountsTitle,
                        onTap: () => context.openDetail(AppRoute.accounts.name),
                      ),
                    ),
                    MenuTile(
                      icon: Iconsax.receipt_2,
                      iconColor: context.menuIcons.subscriptions,
                      title: l10n.subscriptionsTitle,
                      onTap: () =>
                          context.openDetail(AppRoute.subscriptions.name),
                    ),
                    UiId(
                      UiIds.profileDebts,
                      child: MenuTile(
                        icon: Iconsax.people,
                        iconColor: context.menuIcons.debts,
                        title: l10n.debtsTitle,
                        onTap: () => context.openDetail(AppRoute.debts.name),
                      ),
                    ),
                    MenuTile(
                      icon: Iconsax.repeat,
                      iconColor: context.menuIcons.recurring,
                      title: l10n.recurringTitle,
                      onTap: () => context.openDetail(AppRoute.recurring.name),
                    ),
                    MenuTile(
                      icon: Iconsax.category,
                      iconColor: context.menuIcons.categories,
                      title: l10n.categoriesTitle,
                      onTap: () => context.openDetail(AppRoute.categories.name),
                    ),
                  ],
                ),
              ),
              FadeSlideIn(
                index: 2,
                child: MenuGroup(
                  title: l10n.profileAppSection,
                  children: [
                    MenuTile(
                      icon: Iconsax.notification,
                      iconColor: context.menuIcons.reminders,
                      title: l10n.remindersTitle,
                      onTap: () => context.openDetail(AppRoute.reminders.name),
                    ),
                    MenuTile(
                      icon: Iconsax.setting_2,
                      iconColor: context.menuIcons.settings,
                      title: l10n.settingsTitle,
                      onTap: () => context.openDetail(AppRoute.settings.name),
                    ),
                    MenuTile(
                      icon: Iconsax.info_circle,
                      iconColor: context.menuIcons.about,
                      title: l10n.aboutTitle,
                      onTap: () => context.openDetail(AppRoute.about.name),
                    ),
                  ],
                ),
              ),
              FadeSlideIn(
                index: 3,
                child: MenuGroup(
                  children: [
                    MenuTile(
                      icon: Iconsax.logout,
                      iconColor: context.menuIcons.logout,
                      title: l10n.logout,
                      destructive: true,
                      onTap: state.isLoading
                          ? null
                          : () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => CustomAlertDialog(
                                  title: context.l10n.logoutTitle,
                                  subTitle: context.l10n.logoutConfirm,
                                  icon: Iconsax.logout,
                                  actionTitle: context.l10n.logout,
                                  onPressed: () => context.pop(true),
                                ),
                              );

                              if (confirm == true) {
                                final controller = ref.read(
                                  authControllerProvider.notifier,
                                );
                                await controller.signOut();
                              }
                            },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
