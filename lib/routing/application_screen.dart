import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class ApplicationScreen extends StatelessWidget {
  const ApplicationScreen({super.key, required this.navigationShell});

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
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        elevation: 2,
        onPressed: () {
          context.pushNamed(AppRoute.transaction.name);
        },
        child: Icon(Iconsax.add),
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
            icon: Icon(Iconsax.home_1),
            activeIcon: Icon(Iconsax.home5),
            // Read by screen readers.
            label: context.l10n.homeTitle,
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.chart_2),
            activeIcon: Icon(Iconsax.chart_215),
            label: context.l10n.overviewTitle,
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.wallet_1),
            activeIcon: Icon(Iconsax.wallet_1),
            label: context.l10n.walletTitle,
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.profile_circle),
            activeIcon: Icon(Iconsax.profile_circle5),
            label: context.l10n.profileTitle,
          ),
        ],
        onTap: _goBranch,
      ),
    );
  }
}
