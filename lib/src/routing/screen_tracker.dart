import 'package:go_router/go_router.dart';
import 'package:matumizi/src/exceptions/crash_reporter.dart';

/// Tells crash reports which screen is open, whenever it changes.
///
/// Sends the route's pattern (`/home/transaction/:id`), never the actual
/// path: ids stay out of the reports. Sheets and dialogs aren't routes:
/// they show as the screen they opened over.
class ScreenTracker {
  ScreenTracker(this._reporter);

  final CrashReporter _reporter;
  GoRouter? _router;
  String? _last;

  /// Follows [router], in place of the one followed before.
  void attach(GoRouter router) {
    detach();
    _router = router;
    router.routerDelegate.addListener(_onChange);
    _onChange();
  }

  void detach() {
    _router?.routerDelegate.removeListener(_onChange);
    _router = null;
  }

  void _onChange() {
    final matches = _router?.routerDelegate.currentConfiguration;
    if (matches == null || matches.isEmpty) return;
    final screen = _screenOf(matches);
    if (screen == _last) return;
    _last = screen;
    _reporter.setScreen(screen).ignore();
  }

  /// A screen opened with `push` isn't in [RouteMatchList.fullPath], which
  /// stays the one below: it is the last match, with its own route list.
  static String _screenOf(RouteMatchList matches) {
    final last = matches.last;
    return last is ImperativeRouteMatch
        ? _screenOf(last.matches)
        : matches.fullPath;
  }
}
