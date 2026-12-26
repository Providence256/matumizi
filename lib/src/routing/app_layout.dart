import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_layout.g.dart';

/// How the tabs are laid out, from the window's size.
enum AppLayout {
  /// A phone: the tabs at the bottom, each screen over the whole width.
  compact,

  /// A tablet too narrow for two columns (iPad mini upright, split
  /// screen): the tabs in a rail on the left, the screens in one column.
  medium,

  /// A tablet: the rail, a tab's main screen on the left and the screen
  /// opened from it on the right (like the iPad's Settings).
  expanded;

  /// From this shortest side on, the screen is a tablet's (Material's
  /// breakpoint: an unfolded foldable is one too).
  static const tabletShortestSide = 600.0;

  /// The rail's width (Material 3's, with the labels).
  static const railWidth = 80.0;

  /// The left column: a phone's width, so the main screens look as on a
  /// phone.
  static const listWidth = 360.0;

  /// The right column (and the single column) grows up to this: wider,
  /// the phone screens look stretched.
  static const maxContentWidth = 720.0;

  /// The right column is never narrower than the left one.
  static const _expandedWidth = railWidth + listWidth * 2;

  static AppLayout forSize(Size size) {
    if (size.shortestSide < tabletShortestSide) return compact;
    return size.width >= _expandedWidth ? expanded : medium;
  }

  /// The layout the tabs are shown in, set by the tabs' scaffold. Compact
  /// outside it (screens shown over the tabs, tests).
  static AppLayout of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLayoutScope>()?.layout ??
      compact;
}

class AppLayoutScope extends InheritedWidget {
  const AppLayoutScope({
    super.key,
    required this.layout,
    this.detailNavigator,
    required super.child,
  });

  final AppLayout layout;

  /// The current tab's navigator: the right column in two columns.
  final GlobalKey<NavigatorState>? detailNavigator;

  @override
  bool updateShouldNotify(AppLayoutScope oldWidget) =>
      layout != oldWidget.layout ||
      detailNavigator != oldWidget.detailNavigator;
}

/// Whether the app runs on a tablet, from the screen's size (not the
/// window's: an iPad in split screen is still one). Read once, when the
/// router is made: on a tablet, the screens opened from a tab stay in the
/// tab (shown on the right), on a phone they cover the tabs.
@Riverpod(keepAlive: true)
bool tabletDevice(Ref ref) {
  final display =
      WidgetsBinding.instance.platformDispatcher.implicitView?.display;
  if (display == null) return false;
  final size = display.size / display.devicePixelRatio;
  return size.shortestSide >= AppLayout.tabletShortestSide;
}

/// Marks the left column in two columns: what is opened from there
/// replaces the right column's screens ([OpenDetail.openDetail]).
class ListPaneScope extends InheritedWidget {
  const ListPaneScope({super.key, required super.child});

  @override
  bool updateShouldNotify(ListPaneScope oldWidget) => false;
}

extension OpenDetail on BuildContext {
  /// Opens a screen from a tab's main screen (a menu entry, a card, a
  /// transaction). From the left column, it takes the place of whatever is
  /// open on the right instead of piling up on it (going back would walk
  /// through every screen opened there). Elsewhere, the right column
  /// included, it is simply pushed, as before.
  void openDetail(String name, {Object? extra}) {
    if (getInheritedWidgetOfExactType<ListPaneScope>() != null) {
      getInheritedWidgetOfExactType<AppLayoutScope>()
          ?.detailNavigator
          ?.currentState
          ?.popUntil((route) => route.isFirst);
    }
    unawaited(pushNamed<void>(name, extra: extra));
  }
}
