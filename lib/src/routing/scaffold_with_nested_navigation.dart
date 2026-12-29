import 'package:matumizi/src/common_widgets/ui_id.dart';
import 'package:matumizi/src/constants/ui_ids.dart';
import 'package:matumizi/src/features/sync/presentation/offline_badge.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/routing/rail_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

/// The tabs: at the bottom on a phone, in a rail on a tablet (with the
/// main screen and the opened one side by side when there is room).
class ScaffoldWithNestedNavigation extends StatelessWidget {
  const ScaffoldWithNestedNavigation({
    super.key,
    required this.navigationShell,
    this.listPanes = const [],
  });

  final StatefulNavigationShell navigationShell;

  /// Each tab's main screen, shown on the left in two columns (the tab's
  /// navigator, on the right, then starts with an empty page:
  /// `BranchRoot`). Null, or missing: the tab takes both columns.
  final List<Widget?> listPanes;

  void _goBranch(int index) {
    if (index != navigationShell.currentIndex) HapticFeedback.selectionClick();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = AppLayout.forSize(MediaQuery.sizeOf(context));
    final tabs = TabDestination.all(context);
    return AppLayoutScope(
      layout: layout,
      detailNavigator: navigationShell
          .route
          .branches[navigationShell.currentIndex]
          .navigatorKey,
      child: layout == AppLayout.compact
          ? _BottomTabs(
              navigationShell: navigationShell,
              tabs: tabs,
              onTab: _goBranch,
            )
          : RailScaffold(
              navigationShell: navigationShell,
              tabs: tabs,
              onTab: _goBranch,
              listPanes: layout == AppLayout.expanded ? listPanes : const [],
            ),
    );
  }
}

/// One tab: its icons and its name (read by screen readers too).
class TabDestination {
  const TabDestination(this.id, this.icon, this.activeIcon, this.label);

  /// For UI tests (`UiIds`).
  final String id;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  static List<TabDestination> all(BuildContext context) {
    final l10n = context.l10n;
    return [
      TabDestination(
        UiIds.tabHome,
        Iconsax.home_1,
        Iconsax.home5,
        l10n.homeTitle,
      ),
      TabDestination(
        UiIds.tabOverview,
        Iconsax.chart_2,
        Iconsax.chart_215,
        l10n.overviewTitle,
      ),
      TabDestination(
        UiIds.tabWallet,
        Iconsax.wallet_1,
        Iconsax.wallet_1,
        l10n.walletTitle,
      ),
      TabDestination(
        UiIds.tabProfile,
        Iconsax.profile_circle,
        Iconsax.profile_circle5,
        l10n.profileTitle,
      ),
    ];
  }
}

/// The "+" that opens a new transaction, in the tab bar or the rail.
class NewTransactionButton extends StatelessWidget {
  const NewTransactionButton({super.key, this.elevation = 2});

  final double elevation;

  @override
  Widget build(BuildContext context) {
    return UiId(
      UiIds.newTransaction,
      child: FloatingActionButton(
        shape: const CircleBorder(),
        elevation: elevation,
        onPressed: () => context.pushNamed(AppRoute.transaction.name),
        child: const Icon(Iconsax.add),
      ),
    );
  }
}

class _BottomTabs extends StatelessWidget {
  const _BottomTabs({
    required this.navigationShell,
    required this.tabs,
    required this.onTab,
  });

  final StatefulNavigationShell navigationShell;
  final List<TabDestination> tabs;
  final ValueChanged<int> onTab;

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
      floatingActionButton: const NewTransactionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        // Colours from the theme (brighter purple in dark mode).
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: [
          for (final tab in tabs)
            BottomNavigationBarItem(
              icon: UiId(tab.id, child: Icon(tab.icon)),
              activeIcon: UiId(tab.id, child: Icon(tab.activeIcon)),
              label: tab.label,
            ),
        ],
        onTap: onTab,
      ),
    );
  }
}
