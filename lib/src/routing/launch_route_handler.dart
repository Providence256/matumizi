import 'dart:developer';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/home_widget/application/home_widget_updater.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/routing/app_router.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

/// Opens the screen a notification or the home screen widget asks for:
/// tapping the daily tracking reminder or the widget's "+" opens "Add
/// transaction", a payment reminder opens Subscriptions, and so on.
///
/// The app may have just been launched by the tap: the screen is opened once
/// the user's data is open and the app itself is shown.
class LaunchRouteHandler {
  LaunchRouteHandler(this._container);

  final ProviderContainer _container;

  static const _widgetAddPayload = 'widget-add';

  /// Screens shown before the app itself (onboarding, sign-in, setup).
  static const _outsideApp = {
    '/',
    '/loading',
    '/auth',
    '/default-currency',
    '/default-account',
  };

  String? _pendingPayload;

  /// Reads what launched the app, then listens for later taps.
  Future<void> start() async {
    final notifications = _container.read(notificationServiceProvider);
    _pendingPayload = await notifications.launchPayload();
    try {
      if (isWidgetAddLink(await widgetLaunchLink())) {
        _pendingPayload ??= _widgetAddPayload;
      }
    } catch (e, st) {
      log(
        'Home widget launch check failed',
        name: 'LaunchRouteHandler',
        error: e,
        stackTrace: st,
      );
    }

    notifications.onOpen = (payload) {
      _pendingPayload = payload;
      openPending();
    };
    HomeWidget.widgetClicked.listen((uri) {
      if (!isWidgetAddLink(uri)) return;
      _pendingPayload = _widgetAddPayload;
      openPending();
    });
  }

  /// Opens the pending screen, if any, once a user's data is open.
  void openPending() {
    final payload = _pendingPayload;
    if (payload == null || _container.read(sessionProvider) == null) return;
    _pendingPayload = null;
    if (payload == _widgetAddPayload) {
      _container
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.widgetAddOpened);
    }
    final route = switch (payload) {
      NotificationService.dailyTrackingPayload ||
      _widgetAddPayload => AppRoute.transaction,
      NotificationService.subscriptionReminderPayload => AppRoute.subscriptions,
      NotificationService.debtReminderPayload => AppRoute.debts,
      _ => null,
    };
    if (route == null) return;

    // Pushed while the loading screen shows, the screen would be replaced
    // by the redirect to Home that follows: wait until the app is shown.
    final router = _container.read(goRouterProvider);
    bool onApp() => !_outsideApp.contains(
      router.routerDelegate.currentConfiguration.uri.path,
    );
    if (onApp()) {
      router.pushNamed(route.name);
      return;
    }
    late final VoidCallback whenOnApp;
    whenOnApp = () {
      if (!onApp()) return;
      router.routerDelegate.removeListener(whenOnApp);
      router.pushNamed(route.name);
    };
    router.routerDelegate.addListener(whenOnApp);
  }
}
