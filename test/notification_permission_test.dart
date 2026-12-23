import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/notifications/application/notification_permission.dart';
import 'package:matumizi/src/features/notifications/data/silent_notification_service.dart';
import 'package:matumizi/src/features/notifications/presentation/notifications_off_banner.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';

void main() {
  group('NotificationPermissionMonitor', () {
    late List<bool> answers;
    late int turnedOn;
    late int checked;

    NotificationPermissionMonitor monitor() => NotificationPermissionMonitor(
      areEnabled: () async {
        final answer = answers.removeAt(0);
        return answer;
      },
      onTurnedOn: () => turnedOn++,
      onChecked: () => checked++,
    );

    setUp(() {
      turnedOn = 0;
      checked = 0;
    });

    test('allowed from the start: nothing to catch up', () async {
      answers = [true, true];
      final m = monitor();
      await m.check();
      await m.check();
      expect(turnedOn, 0);
      expect(checked, 2);
    });

    test('turned on in the settings: catches up once', () async {
      answers = [false, false, true, true];
      final m = monitor();
      for (var i = 0; i < 4; i++) {
        await m.check();
      }
      expect(turnedOn, 1);
    });

    test('turned off: nothing to do (the system drops them)', () async {
      answers = [true, false];
      final m = monitor();
      await m.check();
      await m.check();
      expect(turnedOn, 0);
    });

    test('a failing check is skipped, not thrown', () async {
      final m = NotificationPermissionMonitor(
        areEnabled: () async => throw StateError('no plugin'),
        onTurnedOn: () => turnedOn++,
        onChecked: () => checked++,
      );
      await expectLater(m.check(), completes);
      expect(checked, 0);
    });
  });

  test('the demo mode never shows the banner', () async {
    final silent = SilentNotificationService(FlutterLocalNotificationsPlugin());
    expect(await silent.areEnabled(), isTrue);
  });

  group('NotificationsOffBanner', () {
    late int opened;

    setUp(() => opened = 0);

    Widget app({required bool enabled, Locale locale = const Locale('en')}) =>
        ProviderScope(
          overrides: [
            notificationsEnabledProvider.overrideWith((ref) async => enabled),
            openNotificationSettingsProvider.overrideWithValue(
              () async => opened++,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: NotificationsOffBanner()),
          ),
        );

    testWidgets('hidden while notifications are allowed', (tester) async {
      await tester.pumpWidget(app(enabled: true));
      await tester.pumpAndSettle();
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('refused: says so and opens the settings', (tester) async {
      await tester.pumpWidget(app(enabled: false));
      await tester.pumpAndSettle();
      expect(find.textContaining('Notifications are off'), findsOneWidget);
      await tester.tap(find.text('Turn on'));
      expect(opened, 1);
    });

    testWidgets('fits in French at 200% on a small phone', (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(app(enabled: false, locale: const Locale('fr')));
      await tester.pumpAndSettle();
      expect(find.text('Activer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
