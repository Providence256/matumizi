// The main screens, light and dark, in French and English, compared pixel
// by pixel with the captures in screens/ (plan, task 7.1).
//
// Run on Linux only (the CI): text is drawn slightly differently on a Mac,
// so the captures would never match there. To update them after a visual
// change, run CI by hand on the branch (GitHub, Actions tab, Run workflow)
// with "Update goldens" ticked: it commits the new captures.
//
// The demo mode's data at a fixed date (withClock): the captures don't
// change from one day to the next.
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/about/data/app_version.dart';
import 'package:matumizi/src/features/account/presentation/account_screen.dart';
import 'package:matumizi/src/features/account/presentation/default_account_screen.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_screen.dart';
import 'package:matumizi/src/features/budget/presentation/budgets_screen.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/demo/data/demo_seed.dart';
import 'package:matumizi/src/features/home/presentation/home_screen.dart';
import 'package:matumizi/src/features/onboarding/presentation/onboarding_screen.dart';
import 'package:matumizi/src/features/overview/presentation/overview_screen.dart';
import 'package:matumizi/src/features/profile/presentation/profile_screen.dart';
import 'package:matumizi/src/features/settings/presentation/settings_screen.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/transaction/presentation/all_transactions_screen.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_screen.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_history_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:toastification/toastification.dart';

import '../helpers/app_fonts.dart';
import '../helpers/recording_auth.dart';

/// A Monday mid-month, mid-morning.
final today = DateTime(2026, 6, 15, 10);

const user = AppUser(
  uid: 'amani',
  email: 'amani@example.com',
  displayName: 'Amani',
);

const languages = ['fr', 'en'];

/// Fixed exchange rates, for one US dollar.
const perDollar = {'USD': 1.0, 'CDF': 2850.0, 'EUR': 0.92};

final screens = <String, Widget Function()>{
  'home': () => const HomeScreen(),
  'overview': () => const OverviewScreen(),
  'transactions': () => const AllTransactionsScreen(),
  'transaction_add': () => const TransactionScreen(),
  'budgets': () => const BudgetsScreen(),
  'accounts': () => const AccountScreen(),
  'transfers': () => const TransferHistoryScreen(),
  'settings': () => const SettingsScreen(),
  'profile': () => const ProfileScreen(),
  'auth': () => const AuthScreen(),
  'onboarding': () => const OnboardingScreen(),
  'account_first': () => const DefaultAccountScreen(),
};

void main() {
  late HiveDataStore store;
  late Directory dir;

  setUpAll(() async {
    await loadAppFonts();
    dir = await Directory.systemTemp.createTemp('goldens');
    store = HiveDataStore();
    await store.init(path: dir.path);
    // One user per language: the demo data is written in the app's.
    for (final language in languages) {
      await store.openSession(language);
      await DemoSeed(
        store,
        lookupAppLocalizations(Locale(language)),
        now: today,
      ).reset();
    }
  });

  tearDownAll(() => dir.delete(recursive: true));

  for (final language in languages) {
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        final capture = '${name}_${language}_${mode.name}';
        testWidgets(capture, skip: !Platform.isLinux, (tester) async {
          await withClock(Clock.fixed(today), () async {
            // An iPhone 15's screen: 390 × 844 points.
            tester.view.physicalSize = const Size(780, 1688);
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            Intl.defaultLocale = language;
            addTearDown(() => Intl.defaultLocale = null);
            await tester.runAsync(() => store.openSession(language));

            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  dataStoreProvider.overrideWithValue(store),
                  attachmentRepositoryProvider.overrideWithValue(
                    AttachmentRepository(Directory('${dir.path}/docs')),
                  ),
                  sessionProvider.overrideWith(
                    () => SessionController.fixed(language),
                  ),
                  authRepositoryProvider.overrideWithValue(
                    RecordingAuth(user: user),
                  ),
                  currentUserProvider.overrideWith((ref) => Stream.value(user)),
                  // Read from the platform, absent in tests.
                  appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
                  exchangeRatesProvider.overrideWith(
                    (ref, base) async => ExchangeRates(
                      base: base,
                      rates: {
                        for (final MapEntry(:key, :value) in perDollar.entries)
                          key: value / perDollar[base]!,
                      },
                      nextUpdateUnix: 4102444800,
                    ),
                  ),
                ],
                child: ToastificationWrapper(
                  child: MaterialApp(
                    debugShowCheckedModeBanner: false,
                    locale: Locale(language),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    theme: AppTheme.lightTheme,
                    darkTheme: AppTheme.darkTheme,
                    themeMode: mode,
                    home: screen(),
                  ),
                ),
              ),
            );
            // Lets the streams deliver, the animations end, the SVGs load.
            for (var i = 0; i < 3; i++) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 50)),
              );
              await tester.pump(const Duration(seconds: 2));
            }

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile('screens/$capture.png'),
            );
          });
        });
      }
    }
  }
}
