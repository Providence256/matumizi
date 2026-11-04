import 'dart:typed_data';

import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/features/budget/domain/budget_alerts.dart';
import 'package:expense_tracker/features/budget/domain/budget_progress.dart';
import 'package:expense_tracker/features/budget/domain/weekly_summary.dart';
import 'package:expense_tracker/features/settings/data/app_preferences.dart';
import 'package:expense_tracker/features/settings/presentation/appearance_screen.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      final controller = AppPreferencesController(box);
      expect(controller.state.themeMode, ThemeMode.system);
      expect(controller.state.locale, isNull);

      await controller.setThemeMode(ThemeMode.dark);
      await controller.setLocale(const Locale('fr'));
      var reloaded = AppPreferencesController(box);
      expect(reloaded.state.themeMode, ThemeMode.dark);
      expect(reloaded.state.locale, const Locale('fr'));

      await controller.setLocale(null);
      reloaded = AppPreferencesController(box);
      expect(reloaded.state.locale, isNull);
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
          appPreferencesProvider.overrideWith(
            (ref) => AppPreferencesController(box),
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
