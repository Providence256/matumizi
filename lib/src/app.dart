import 'dart:async';

import 'package:matumizi/src/common_widgets/tablet_frame.dart';
import 'package:matumizi/src/features/lock/presentation/app_lock_gate.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/settings/application/app_preferences_controller.dart';
import 'package:matumizi/src/features/settings/data/launch_theme_repository.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_router.dart';
import 'package:matumizi/src/routing/welcome_splash.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Kept in step at each start (a restored backup, an older version):
    // the launch screen follows the app's theme, not only after a change.
    unawaited(
      ref
          .read(launchThemeRepositoryProvider)
          .apply(ref.read(appPreferencesProvider).themeMode),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The phone's language changed while the app was open: with "system
  /// language", amounts and dates must follow, not only the texts.
  @override
  void didChangeLocales(List<Locale>? locales) {
    ref.invalidate(appLocaleProvider);
  }

  /// Text follows the phone's size up to 200 % (every screen is checked
  /// there: GOLDENS_TEXT_SCALE=2). Beyond, only the largest accessibility
  /// sizes, a phone screen can't hold the labels any more.
  static const _maxTextScale = 2.0;

  @override
  Widget build(BuildContext context) {
    final goRouter = ref.watch(goRouterProvider);
    final preferences = ref.watch(appPreferencesProvider);
    // DateFormat and NumberFormat (MoneyFormat) read this default.
    Intl.defaultLocale = ref.watch(appLocaleProvider).languageCode;

    final dark = switch (preferences.themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };

    return TabletFrame(
      background: (dark ? AppTheme.darkTheme : AppTheme.lightTheme)
          .scaffoldBackgroundColor,
      child: ToastificationWrapper(
        config: const ToastificationConfig(marginBuilder: toastMargin),
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => context.l10n.appTitle,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: preferences.themeMode,
          locale: preferences.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: goRouter,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            maxScaleFactor: _maxTextScale,
            // The welcome screen covers the lock screen too: it comes first.
            child: WelcomeSplash(child: AppLockGate(child: child!)),
          ),
        ),
      ),
    );
  }
}

/// Toasts at the bottom sit above the tab bar: over it, they would take
/// the taps meant for the tabs (and the screens' bottom buttons) for as
/// long as they show. The safe area is added by toastification.
EdgeInsetsGeometry toastMargin(BuildContext context, AlignmentGeometry at) {
  const gap = 12.0;
  final y = at.resolve(Directionality.of(context)).y;
  return switch (y) {
    <= -0.5 => const EdgeInsets.only(top: gap),
    >= 0.5 => const EdgeInsets.only(
      bottom: kBottomNavigationBarHeight + gap * 2,
    ),
    _ => EdgeInsets.zero,
  };
}
