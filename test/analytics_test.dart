import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/data/analytics_preferences_repository.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/analytics/presentation/usage_statistics_tile.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_controller.dart';
import 'package:matumizi/src/features/budget/data/budget_repository.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/budget/presentation/budget_form_data.dart';
import 'package:matumizi/src/features/budget/presentation/budget_providers.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/localization/app_localizations.dart';

import 'helpers/fake_analytics.dart';
import 'helpers/recording_auth.dart';

/// Budgets in a list: no Hive adapter needed.
class _MemoryBudgets implements BudgetRepository {
  final budgets = <Budget>[];

  @override
  Stream<List<Budget>> watchAll() => Stream.value(getAll());

  @override
  Future<void> delete(String id) async =>
      budgets.removeWhere((b) => b.id == id);

  @override
  List<Budget> getAll() => List.of(budgets);

  @override
  Future<void> save(Budget budget) async {
    budgets.removeWhere((b) => b.id == budget.id);
    budgets.add(budget);
  }
}

class _FailingClient extends FakeAnalyticsClient {
  @override
  Future<void> logEvent(AnalyticsEvent event) async =>
      throw StateError('offline');
}

class _RecordingLogger extends ErrorLogger {
  final messages = <String>[];

  @override
  void logError(
    Object error,
    StackTrace? stackTrace, {
    bool expected = false,
    required String message,
  }) => messages.add(message);
}

void main() {
  late Box<String> preferences;

  // In-memory box: disk writes never complete inside testWidgets' clock.
  setUp(() async {
    preferences = await Hive.openBox<String>(
      'prefs${DateTime.now().microsecondsSinceEpoch}',
      bytes: Uint8List(0),
    );
  });

  tearDown(() => preferences.close());

  AnalyticsService service(FakeAnalyticsClient client, {ErrorLogger? logger}) =>
      AnalyticsService(
        client: client,
        preferences: AnalyticsPreferencesRepository(preferences),
        logger: logger ?? const ErrorLogger(),
      );

  group('AnalyticsService', () {
    test('on by default: start() turns collection on', () async {
      final client = FakeAnalyticsClient();
      final analytics = service(client);

      await analytics.start();

      expect(analytics.enabled, isTrue);
      expect(client.collectionEnabled, isTrue);
    });

    test('the performance measures follow the switch', () async {
      final performance = FakePerformanceClient();
      final analytics = AnalyticsService(
        client: FakeAnalyticsClient(),
        preferences: AnalyticsPreferencesRepository(preferences),
        logger: const ErrorLogger(),
        performance: performance,
      );

      await analytics.start();
      expect(performance.collectionEnabled, isTrue);

      await analytics.setEnabled(false);
      expect(performance.collectionEnabled, isFalse);
    });

    test('switched off: nothing is sent, the choice is kept', () async {
      final client = FakeAnalyticsClient();
      final analytics = service(client);

      await analytics.setEnabled(false);
      analytics
        ..track(AnalyticsEvent.transferAdded)
        ..screen('home')
        ..userProperty(AnalyticsUserProperty.theme, 'dark');
      await pumpEventQueue();

      expect(client.collectionEnabled, isFalse);
      expect(client.events, isEmpty);
      expect(client.screens, isEmpty);
      expect(client.properties, isEmpty);
      expect(
        preferences.get(AnalyticsPreferencesRepository.enabledKey),
        'false',
      );

      // Next launch.
      final next = FakeAnalyticsClient();
      await service(next).start();
      expect(next.collectionEnabled, isFalse);
    });

    test('sends events, screens and user properties while on', () async {
      final client = FakeAnalyticsClient();
      final analytics = service(client);

      analytics
        ..track(AnalyticsEvent.goalCreated)
        ..screen('budgets')
        ..userProperty(AnalyticsUserProperty.defaultCurrency, 'CDF');
      await pumpEventQueue();

      expect(client.events, [AnalyticsEvent.goalCreated]);
      expect(client.screens, ['budgets']);
      expect(client.properties, {AnalyticsUserProperty.defaultCurrency: 'CDF'});
    });

    test('a failed send is logged, never thrown', () async {
      final logger = _RecordingLogger();
      final analytics = service(_FailingClient(), logger: logger);

      analytics.track(AnalyticsEvent.debtCreated);
      await pumpEventQueue();

      expect(logger.messages, ['Analytics: debt_created']);
    });
  });

  group('AnalyticsEvent', () {
    test('parameters carry no amount, only categories', () {
      final event = AnalyticsEvent.budgetCreated(BudgetPeriod.monthly);

      expect(event.name, 'budget_created');
      expect(event.parameters, {'period': 'monthly'});
      expect(event, AnalyticsEvent.budgetCreated(BudgetPeriod.monthly));
      expect(event, isNot(AnalyticsEvent.budgetCreated(BudgetPeriod.weekly)));
    });

    test('names fit Google Analytics (snake case, 40 characters)', () {
      final events = [
        AnalyticsEvent.signUp(SignUpMethod.google),
        AnalyticsEvent.dataExported(ExportFormat.csv),
        AnalyticsEvent.firstAccountCreated,
        AnalyticsEvent.firstTransactionAdded,
        AnalyticsEvent.firstBudgetCreated,
        AnalyticsEvent.transferAdded,
        AnalyticsEvent.goalCreated,
        AnalyticsEvent.debtCreated,
        AnalyticsEvent.reminderCreated,
        AnalyticsEvent.dataRestored,
        AnalyticsEvent.appLockEnabled,
        AnalyticsEvent.widgetAddOpened,
      ];
      for (final event in events) {
        expect(event.name, matches(RegExp(r'^[a-z][a-z_]{0,39}$')));
      }
    });
  });

  group('events from the app', () {
    late FakeAnalyticsClient client;

    setUp(() => client = FakeAnalyticsClient());

    ProviderContainer container({
      AuthRepository? auth,
      BudgetRepository? budgets,
    }) {
      final c = ProviderContainer(
        overrides: [
          analyticsServiceProvider.overrideWithValue(fakeAnalytics(client)),
          if (auth != null) authRepositoryProvider.overrideWithValue(auth),
          if (budgets != null)
            budgetRepositoryProvider.overrideWithValue(budgets),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('e-mail sign-up, not sign-in', () async {
      final c = container(auth: RecordingAuth(signedIn: false));
      final controller = c.read(authControllerProvider.notifier);

      await controller.submit('a@x.io', 'secret12', isSignUp: false);
      await pumpEventQueue();
      expect(client.events, isEmpty);

      await controller.submit('b@x.io', 'secret12', isSignUp: true);
      await pumpEventQueue();
      expect(client.events, [AnalyticsEvent.signUp(SignUpMethod.email)]);
    });

    test('Google: a sign-up only for a new account', () async {
      await container(
        auth: RecordingAuth(signedIn: false),
      ).read(authControllerProvider.notifier).signInWithGoogle();
      await container(
        auth: RecordingAuth(signedIn: false, existingUser: true),
      ).read(authControllerProvider.notifier).signInWithGoogle();
      await container(
        auth: RecordingAuth(signedIn: false, googleCancels: true),
      ).read(authControllerProvider.notifier).signInWithGoogle();
      await pumpEventQueue();

      expect(client.events, [AnalyticsEvent.signUp(SignUpMethod.google)]);
    });

    test('budget created, the first one flagged, an edit not', () async {
      final budgets = _MemoryBudgets();
      final c = container(budgets: budgets);
      final controller = c.read(budgetSaveProvider.notifier);
      final form = BudgetFormData(
        name: 'Food',
        amount: 100,
        currency: Currency(code: 'USD', name: 'US Dollar', symbol: r'$'),
      );

      await controller.save(form);
      await controller.save(form.copyWith(period: BudgetPeriod.weekly));
      await controller.save(BudgetFormData.fromBudget(budgets.budgets.first));
      await pumpEventQueue();

      expect(client.events, [
        AnalyticsEvent.budgetCreated(BudgetPeriod.monthly),
        AnalyticsEvent.firstBudgetCreated,
        AnalyticsEvent.budgetCreated(BudgetPeriod.weekly),
      ]);
    });
  });

  testWidgets('the Settings switch turns statistics off and on', (
    tester,
  ) async {
    final client = FakeAnalyticsClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analyticsServiceProvider.overrideWithValue(service(client)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('fr'),
          home: Scaffold(body: UsageStatisticsTile()),
        ),
      ),
    );

    expect(find.text('Partager des statistiques anonymes'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(client.collectionEnabled, isFalse);
    expect(preferences.get(AnalyticsPreferencesRepository.enabledKey), 'false');

    await tester.tap(find.text('Partager des statistiques anonymes'));
    await tester.pump();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(client.collectionEnabled, isTrue);
  });
}
