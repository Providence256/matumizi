import 'dart:typed_data';

import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/domain/budget_alerts.dart';
import 'package:matumizi/src/features/budget/domain/budget_progress.dart';
import 'package:matumizi/src/features/budget/domain/weekly_summary.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/settings/application/app_preferences_controller.dart';
import 'package:matumizi/src/features/settings/presentation/appearance_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/settings/data/app_preferences_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'helpers/l10n.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

void main() {
  group('in French', () {
    setUp(() => Intl.defaultLocale = 'fr');
    tearDown(() => Intl.defaultLocale = null);

    final budget = Budget(
      id: 'b',
      name: 'Courses',
      amount: 1500,
      currency: eur,
      period: BudgetPeriod.monthly,
      createdAt: DateTime(2026),
    );
    BudgetProgress spent(double amount) => BudgetProgress.compute(
      budget: budget,
      transactions: [
        Transaction(
          id: 't',
          categoryId: 'food',
          type: TransactionType.expense,
          date: DateTime(2026, 10, 10),
          accountId: 'acc',
          accountCurrency: eur,
          amountInAccountCurr: amount,
        ),
      ],
      now: DateTime(2026, 10, 21),
      toBudgetCurrency: (t) => t.amountInAccountCurr,
    );

    // French uses a narrow no-break space as thousands separator.
    String normalize(String s) => s.replaceAll(' ', ' ');

    test('amounts: comma decimals, symbol after', () {
      expect(normalize(MoneyFormat.format(1234.5, eur)), '1 234,50 €');
    });

    test('budget alert', () {
      final alert = BudgetAlert(spent(1600));
      expect(alert.title(fr), 'Budget dépassé : Courses');
      expect(
        normalize(alert.body(fr)),
        'Vous dépassez de 100,00 € votre limite de 1 500,00 € ce mois-ci.',
      );
    });

    test('weekly recap', () {
      final summary = buildWeeklySummary([spent(1300)], fr)!;
      expect(summary.title, 'Récap de la semaine : 1 budget presque atteint');
      expect(
        normalize(summary.body),
        '1 proche de la limite\nCourses : 1 300,00 € sur 1 500,00 € (87 %)',
      );
    });
  });

  group('preferences', () {
    test('resolveLocale: chosen, else device if supported, else English', () {
      expect(
        resolveLocale(const Locale('fr'), const [Locale('en')]).languageCode,
        'fr',
      );
      expect(
        resolveLocale(null, const [Locale('fr', 'CA')]).languageCode,
        'fr',
      );
      expect(
        resolveLocale(null, const [Locale('de'), Locale('en')]).languageCode,
        'en',
      );
      expect(resolveLocale(null, const [Locale('ja')]).languageCode, 'en');
    });

    test('theme and language are persisted', () async {
      final box = await Hive.openBox<String>('p1', bytes: Uint8List(0));
      // A new container reads the preferences again, like an app restart.
      ProviderContainer open() {
        final container = ProviderContainer(
          overrides: [
            appPreferencesRepositoryProvider.overrideWithValue(
              AppPreferencesRepository(box),
            ),
          ],
        );
        addTearDown(container.dispose);
        return container;
      }

      final container = open();
      expect(
        container.read(appPreferencesProvider).themeMode,
        ThemeMode.system,
      );
      expect(container.read(appPreferencesProvider).locale, isNull);

      final controller = container.read(appPreferencesProvider.notifier);
      await controller.setThemeMode(ThemeMode.dark);
      await controller.setLocale(const Locale('fr'));
      var reloaded = open().read(appPreferencesProvider);
      expect(reloaded.themeMode, ThemeMode.dark);
      expect(reloaded.locale, const Locale('fr'));

      await controller.setLocale(null);
      reloaded = open().read(appPreferencesProvider);
      expect(reloaded.locale, isNull);
      await box.close();
    });
  });

  testWidgets('choosing Français translates the app at once', (tester) async {
    late Box<String> box;
    await tester.runAsync(() async {
      box = await Hive.openBox<String>('p2', bytes: Uint8List(0));
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesRepositoryProvider.overrideWithValue(
            AppPreferencesRepository(box),
          ),
        ],
        // Wired like MyApp: theme and language come from the preferences.
        child: Consumer(
          builder: (context, ref, _) {
            final preferences = ref.watch(appPreferencesProvider);
            return MaterialApp(
              locale: preferences.locale ?? const Locale('en'),
              themeMode: preferences.themeMode,
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AppearanceScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text('Apparence'), findsOneWidget);
    expect(find.text('Sombre'), findsOneWidget);

    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(AppearanceScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
