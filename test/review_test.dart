import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/about/data/app_version.dart';
import 'package:matumizi/src/features/about/presentation/about_screen.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/goals/data/goals_repository.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/goals/presentation/goal_controller.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';
import 'package:matumizi/src/features/review/data/review_repository.dart';
import 'package:matumizi/src/features/review/domain/review_policy.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/utils/id_generator.dart';

import 'helpers/fake_review.dart';
import 'helpers/hive_adapters.dart';

void main() {
  final firstOpen = DateTime(2027, 1, 1);
  var boxId = 0;
  Future<Box<String>> memoryBox() =>
      Hive.openBox<String>('review${boxId++}', bytes: Uint8List(0));

  group('ReviewPolicy', () {
    bool ask({
      DateTime? opened,
      DateTime? now,
      int transactions = 10,
      DateTime? lastAsked,
      String? lastVersion,
      String version = '1.0.0',
    }) => ReviewPolicy.shouldAsk(
      history: ReviewHistory(
        firstOpen: opened ?? firstOpen,
        lastAsked: lastAsked,
        lastAskedVersion: lastVersion,
      ),
      now: now ?? firstOpen.add(const Duration(days: 7)),
      transactionCount: transactions,
      version: version,
    );

    test('asks after 7 days and 10 transactions', () {
      expect(ask(), isTrue);
    });

    test('never during the first week', () {
      expect(ask(now: firstOpen.add(const Duration(days: 6))), isFalse);
    });

    test('never with the first opening unknown', () {
      expect(
        ReviewPolicy.shouldAsk(
          history: const ReviewHistory(firstOpen: null),
          now: firstOpen,
          transactionCount: 50,
          version: '1.0.0',
        ),
        isFalse,
      );
    });

    test('never under 10 transactions', () {
      expect(ask(transactions: 9), isFalse);
    });

    test('once per version', () {
      final now = firstOpen.add(const Duration(days: 400));
      final asked = firstOpen.add(const Duration(days: 10));
      expect(ask(now: now, lastAsked: asked, lastVersion: '1.0.0'), isFalse);
      expect(
        ask(now: now, lastAsked: asked, lastVersion: '1.0.0', version: '1.1.0'),
        isTrue,
      );
    });

    test('120 days between two requests, even in a new version', () {
      final asked = firstOpen.add(const Duration(days: 10));
      expect(
        ask(
          now: asked.add(const Duration(days: 119)),
          lastAsked: asked,
          lastVersion: '1.0.0',
          version: '1.1.0',
        ),
        isFalse,
      );
      expect(
        ask(
          now: asked.add(const Duration(days: 120)),
          lastAsked: asked,
          lastVersion: '1.0.0',
          version: '1.1.0',
        ),
        isTrue,
      );
    });
  });

  group('ReviewService', () {
    late FakeInAppReview store;
    late Box<String> preferences;
    late ReviewRepository repository;
    late DateTime now;
    late int transactions;

    setUpAll(registerAdapters);

    setUp(() async {
      store = FakeInAppReview();
      preferences = await memoryBox();
      repository = ReviewRepository(
        inAppReview: store,
        preferences: preferences,
      );
      now = firstOpen;
      transactions = 20;
    });

    ReviewService service({String version = '1.0.0'}) => ReviewService(
      repository: repository,
      transactionCount: () => transactions,
      version: () async => version,
      now: () => now,
      askDelay: Duration.zero,
    );

    test('the first opening is recorded once', () async {
      await service().recordFirstOpen();
      now = firstOpen.add(const Duration(days: 3));
      await service().recordFirstOpen();
      expect(repository.read().firstOpen, firstOpen);
    });

    test('asks once a week has passed, then not again this version', () async {
      await service().recordFirstOpen();
      await service().onPositiveMoment();
      expect(store.requests, 0, reason: 'first day');

      now = firstOpen.add(const Duration(days: 8));
      await service().onPositiveMoment();
      expect(store.requests, 1);
      expect(repository.read().lastAsked, now);
      expect(repository.read().lastAskedVersion, '1.0.0');

      now = firstOpen.add(const Duration(days: 300));
      await service().onPositiveMoment();
      expect(store.requests, 1, reason: 'same version');
      await service(version: '1.1.0').onPositiveMoment();
      expect(store.requests, 2);
    });

    test('nothing, and nothing recorded, without the store', () async {
      store.available = false;
      await service().recordFirstOpen();
      now = firstOpen.add(const Duration(days: 8));
      await service().onPositiveMoment();
      expect(store.requests, 0);
      expect(repository.read().lastAsked, isNull);
    });

    test('a failing store is only logged', () async {
      final broken = ReviewService(
        repository: repository,
        transactionCount: () => throw StateError('no session'),
        version: () async => '1.0.0',
        now: () => firstOpen.add(const Duration(days: 8)),
      );
      await service().recordFirstOpen();
      await expectLater(broken.onPositiveMoment(), completes);
      expect(store.requests, 0);
    });

    test('"Rate the app" on iOS only with the App Store ID', () async {
      expect(service().canOpenStoreListing(isIOS: false), isTrue);
      expect(service().canOpenStoreListing(isIOS: true), isFalse);
      final withId = ReviewService(
        repository: ReviewRepository(
          inAppReview: store,
          preferences: preferences,
          appStoreId: '123',
        ),
        transactionCount: () => 0,
        version: () async => '1.0.0',
      );
      expect(withId.canOpenStoreListing(isIOS: true), isTrue);
      await withId.openStoreListing();
      expect(store.listings, ['123']);
    });
  });

  group('About screen', () {
    late FakeInAppReview store;
    late Box<String> preferences;

    setUp(() async {
      store = FakeInAppReview();
      preferences = await memoryBox();
    });

    Widget app({ReviewService? review}) => ProviderScope(
      overrides: [
        appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
        reviewServiceProvider.overrideWithValue(review),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AboutScreen()),
      ),
    );

    testWidgets('"Rate the app" opens the store page', (tester) async {
      await tester.pumpWidget(
        app(
          review: ReviewService(
            repository: ReviewRepository(
              inAppReview: store,
              preferences: preferences,
            ),
            transactionCount: () => 0,
            version: () async => '1.0.0',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rate the app'));
      await tester.pumpAndSettle();
      expect(store.listings, [null]);
    });

    testWidgets('hidden without reviews (tests, demo mode)', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Rate the app'), findsNothing);
    });

    testWidgets('hidden on iOS until the App Store ID is known', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          review: ReviewService(
            repository: ReviewRepository(
              inAppReview: store,
              preferences: preferences,
            ),
            transactionCount: () => 0,
            version: () async => '1.0.0',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Rate the app'), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('Positive moments', () {
    late CountingReviewService review;
    late GoalsRepository goals;
    late ProviderContainer container;

    setUpAll(registerAdapters);

    setUp(() async {
      review = CountingReviewService();
      goals = GoalsRepository(
        await Hive.openBox<SavingsGoal>('g${boxId++}', bytes: Uint8List(0)),
        await Hive.openBox<GoalContribution>(
          'c${boxId++}',
          bytes: Uint8List(0),
        ),
      );
      var id = 0;
      container = ProviderContainer(
        overrides: [
          goalsRepositoryProvider.overrideWithValue(goals),
          reviewServiceProvider.overrideWithValue(review),
          idGeneratorProvider.overrideWithValue(() => 'id${id++}'),
        ],
      );
      addTearDown(container.dispose);
      container.listen(goalControllerProvider, (_, _) {});
      await goals.saveGoal(
        SavingsGoal(
          id: 'bike',
          name: 'Bike',
          target: 100,
          currency: Currency(code: 'USD', name: 'US Dollar'),
          color: Colors.blue,
          createdAt: firstOpen,
        ),
      );
    });

    test('reaching a goal is one, saving towards it is not', () async {
      final controller = container.read(goalControllerProvider.notifier);
      await controller.addContribution(goalId: 'bike', amount: 60);
      expect(review.moments, 0);
      await controller.addContribution(goalId: 'bike', amount: 40);
      expect(review.moments, 1, reason: 'goal reached');
      await controller.addContribution(goalId: 'bike', amount: 10);
      expect(review.moments, 1, reason: 'already reached');
    });
  });
}
