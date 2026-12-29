import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:matumizi/src/common_widgets/ui_id.dart';
import 'package:matumizi/src/features/sync/presentation/offline_badge.dart';
import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/routing/scaffold_with_nested_navigation.dart';

/// The tabs on a tablet: a rail on the left (with the "+"), then the tab's
/// main screen and the screen opened from it side by side, or the tab
/// alone in one column.
class RailScaffold extends StatelessWidget {
  const RailScaffold({
    super.key,
    required this.navigationShell,
    required this.tabs,
    required this.onTab,
    required this.listPanes,
  });

  final StatefulNavigationShell navigationShell;
  final List<TabDestination> tabs;
  final ValueChanged<int> onTab;

  /// Each tab's main screen for the left column; empty in one column.
  final List<Widget?> listPanes;

  @override
  Widget build(BuildContext context) {
    final index = navigationShell.currentIndex;
    final split = index < listPanes.length && listPanes[index] != null;
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              selectedIndex: index,
              onDestinationSelected: onTab,
              leading: const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 16),
                child: NewTransactionButton(elevation: 0),
              ),
              destinations: [
                for (final tab in tabs)
                  NavigationRailDestination(
                    icon: UiId(tab.id, child: Icon(tab.icon)),
                    selectedIcon: UiId(tab.id, child: Icon(tab.activeIcon)),
                    label: Text(tab.label),
                  ),
              ],
            ),
          ),
          _ListColumn(visible: split, index: index, panes: listPanes),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // A semantics container of its own: its screens' modal
                // barriers would otherwise hide the rail and the left
                // column, painted before, from screen readers.
                Semantics(
                  container: true,
                  child: _Pane(child: navigationShell),
                ),
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 24,
                  child: SafeArea(child: Center(child: OfflineBadge())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The left column: the main screen of the tab, each kept alive once
/// opened (scroll position), like the tabs themselves. Takes no room for a
/// tab without one (Overview), or in one column.
class _ListColumn extends StatefulWidget {
  const _ListColumn({
    required this.visible,
    required this.index,
    required this.panes,
  });

  final bool visible;
  final int index;
  final List<Widget?> panes;

  @override
  State<_ListColumn> createState() => _ListColumnState();
}

class _ListColumnState extends State<_ListColumn> {
  final _opened = <int>{};

  @override
  Widget build(BuildContext context) {
    if (widget.visible) _opened.add(widget.index);
    if (_opened.isEmpty) return const SizedBox.shrink();
    final visible = widget.visible;
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: ExcludeFocus(
          excluding: !visible,
          child: Row(
            children: [
              SizedBox(
                width: AppLayout.listWidth,
                child: _Pane(
                  keepRightPadding: false,
                  maxWidth: AppLayout.listWidth,
                  child: ListPaneScope(
                    child: IndexedStack(
                      index: widget.index,
                      children: [
                        for (var i = 0; i < widget.panes.length; i++)
                          _opened.contains(i)
                              ? widget.panes[i] ?? const SizedBox.shrink()
                              : const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
              ),
              const VerticalDivider(width: 1, thickness: 1),
            ],
          ),
        ),
      ),
    );
  }
}

/// A column of screens made for a phone: no wider than [maxWidth],
/// centred, and telling its screens its own size (sheets, dialogs and
/// layouts that read the screen's width). The rail already keeps clear of
/// the left edge.
class _Pane extends StatelessWidget {
  const _Pane({
    required this.child,
    this.maxWidth = AppLayout.maxContentWidth,
    this.keepRightPadding = true,
  });

  final Widget child;
  final double maxWidth;
  final bool keepRightPadding;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    EdgeInsets inside(EdgeInsets e) =>
        e.copyWith(left: 0, right: keepRightPadding ? e.right : 0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, maxWidth);
        return Center(
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            child: MediaQuery(
              data: data.copyWith(
                size: Size(width, constraints.maxHeight),
                padding: inside(data.padding),
                viewPadding: inside(data.viewPadding),
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
