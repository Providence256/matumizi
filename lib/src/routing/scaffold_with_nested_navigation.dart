import 'package:matumizi/src/features/sync/presentation/offline_badge.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class ScaffoldWithNestedNavigation extends StatelessWidget {
  const ScaffoldWithNestedNavigation({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    if (index != navigationShell.currentIndex) HapticFeedback.selectionClick();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          navigationShell,
          // Just above the docked "+" button.
          const Positioned(
            left: 16,
            right: 16,
            bottom: 44,
            child: Center(child: OfflineBadge()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        elevation: 2,
        onPressed: () {
          context.pushNamed(AppRoute.transaction.name);
        },
        child: const Icon(Iconsax.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        // Colours from the theme (brighter purple in dark mode).
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Iconsax.home_1),
            activeIcon: const Icon(Iconsax.home5),
            // Read by screen readers.
            label: context.l10n.homeTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Iconsax.chart_2),
            activeIcon: const Icon(Iconsax.chart_215),
            label: context.l10n.overviewTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Iconsax.wallet_1),
            activeIcon: const Icon(Iconsax.wallet_1),
            label: context.l10n.walletTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Iconsax.profile_circle),
            activeIcon: const Icon(Iconsax.profile_circle5),
            label: context.l10n.profileTitle,
          ),
        ],
        onTap: _goBranch,
      ),
    );
  }
}
