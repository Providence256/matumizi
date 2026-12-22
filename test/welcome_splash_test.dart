import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/routing/welcome_splash.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/theme/theme_x.dart';

Widget app(Locale locale, {ThemeMode themeMode = ThemeMode.light}) =>
    MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => WelcomeSplash(child: child!),
      home: const Scaffold(body: Text('home')),
    );

/// Shows the app, and lets the logo load: the welcome screen starts then.
Future<void> start(
  WidgetTester tester,
  Locale locale, {
  ThemeMode themeMode = ThemeMode.light,
}) async {
  await tester.pumpWidget(app(locale, themeMode: themeMode));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows the name and what the app does, then the app', (
    tester,
  ) async {
    await start(tester, const Locale('fr'));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('matumizi'), findsOneWidget);
    expect(find.text('Suivi des dépenses et du budget'), findsOneWidget);
    expect(find.textContaining('Voyez où va votre argent'), findsOneWidget);

    await tester.pump(WelcomeSplash.duration);
    await tester.pump();
    expect(find.text('matumizi'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text, in English', (tester) async {
    tester.view.physicalSize = const Size(320, 568) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await start(tester, const Locale('en'));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Expense and budget tracker'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  /// The welcome screen's background colour.
  Color background(WidgetTester tester) => tester
      .widget<Material>(
        find
            .descendant(
              of: find.byType(WelcomeView),
              matching: find.byType(Material),
            )
            .first,
      )
      .color!;

  testWidgets('follows the app theme, not the phone', (tester) async {
    // Phone light, app set to dark.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await start(tester, const Locale('fr'), themeMode: ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 900));

    final dark = AppPalette.forBrightness(Brightness.dark);
    expect(background(tester), dark.splashBackground);
    final wordmark = tester.widget<Text>(find.text('matumizi'));
    expect(wordmark.style!.color, dark.splashWordmark);
  });

  testWidgets('blends from the native launch screen when they differ', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await start(tester, const Locale('fr'), themeMode: ThemeMode.dark);
    // First frame: the native (light) colour, which the phone showed.
    expect(
      background(tester),
      AppPalette.forBrightness(Brightness.light).splashBackground,
    );
  });
}
