import 'package:matumizi/src/exceptions/error_logger.dart';
import 'dart:async';
import 'dart:io';

import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/overview/application/reports_service.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

/// What the home screen widget shows, already in the user's language.
@immutable
class HomeWidgetContent {
  const HomeWidgetContent({
    required this.label,
    required this.balance,
    required this.month,
    required this.add,
  });

  final String label;
  final String balance;
  final String month;

  /// Spoken by screen readers on the "+" button.
  final String add;

  Map<String, String> toData() => {
    'label': label,
    'balance': balance,
    'month': month,
    'add': add,
  };

  @override
  bool operator ==(Object other) =>
      other is HomeWidgetContent &&
      other.label == label &&
      other.balance == balance &&
      other.month == month &&
      other.add == add;

  @override
  int get hashCode => Object.hash(label, balance, month, add);
}

/// Signed out: no amounts. App lock on: amounts hidden, since the widget is
/// visible to anyone holding the phone.
final homeWidgetContentProvider = Provider<HomeWidgetContent>((ref) {
  final l10n = ref.watch(appLocalizationsProvider);
  HomeWidgetContent text(String balance, String month) => HomeWidgetContent(
    label: l10n.totalBalance,
    balance: balance,
    month: month,
    add: l10n.widgetAdd,
  );

  if (ref.watch(sessionProvider) == null) {
    return text('—', l10n.widgetSignedOut);
  }
  if (ref.watch(appLockProvider.select((s) => s.enabled))) {
    return text('••••', l10n.widgetHidden);
  }

  final currency = ref.watch(defaultCurrencyProvider);
  final balance = ref.watch(totalBalanceProvider);
  final expense = ref.watch(currentMonthSummaryProvider).value?.expense ?? 0;
  return text(
    MoneyFormat.format(balance, currency),
    l10n.widgetMonthExpenses(MoneyFormat.format(expense, currency)),
  );
});

/// Sends the content to the widget when it changes (debounced: a sync can
/// change many things at once).
class HomeWidgetUpdater {
  HomeWidgetUpdater({
    Future<void> Function(HomeWidgetContent content)? send,
    this.delay = const Duration(seconds: 1),
    ErrorLogger logger = const ErrorLogger(),
  }) : _send = send ?? _sendToWidget,
       _logger = logger;

  final ErrorLogger _logger;

  final Future<void> Function(HomeWidgetContent) _send;
  final Duration delay;
  HomeWidgetContent? _sent;
  Timer? _timer;

  /// Android class of the widget (BalanceWidgetProvider.kt).
  static const androidName = 'BalanceWidgetProvider';

  /// iOS widget kind (ios/BalanceWidget/BalanceWidget.swift).
  static const iOSName = 'BalanceWidget';

  /// Shared by the app and the iOS widget (Runner.entitlements).
  static const appGroupId = 'group.app.matumizi';

  void update(HomeWidgetContent content) {
    _timer?.cancel();
    _timer = Timer(delay, () async {
      if (content == _sent) return;
      try {
        await _send(content);
        _sent = content;
      } catch (e, st) {
        // No widget support (tests, a platform without the widget).
        _logger.logError(
          e,
          st,
          message: 'Home widget update failed',
          expected: true,
        );
      }
    });
  }

  void dispose() => _timer?.cancel();

  static Future<void> _sendToWidget(HomeWidgetContent content) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    // iOS: the widget reads the App Group's data ("AppGroupId not set"
    // without it). Android ignores it.
    if (Platform.isIOS) await HomeWidget.setAppGroupId(appGroupId);
    for (final entry in content.toData().entries) {
      await HomeWidget.saveWidgetData<String>(entry.key, entry.value);
    }
    await HomeWidget.updateWidget(androidName: androidName, iOSName: iOSName);
  }
}

/// The widget link that launched the app, if any. Android: read from
/// MainActivity (home_widget's own `initiallyLaunchedFromHomeWidget` misses
/// it with the FragmentActivity the fingerprint unlock needs). iOS: from
/// home_widget.
Future<Uri?> widgetLaunchLink() async {
  if (Platform.isIOS) return HomeWidget.initiallyLaunchedFromHomeWidget();
  if (!Platform.isAndroid) return null;
  final link = await const MethodChannel(
    'matumizi/launch',
  ).invokeMethod<String>('takeLaunchLink');
  return link == null ? null : Uri.tryParse(link);
}

/// "+" on the widget opens the app with this link (with `?homeWidget` on
/// iOS, for home_widget).
bool isWidgetAddLink(Uri? uri) =>
    uri != null && uri.scheme == 'expensetracker' && uri.host == 'add';
