import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:matumizi/src/routing/screen_tracker.dart';

import 'crash_reporting_test.dart' show FakeCrashReporter;

void main() {
  GoRouter router() => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Text('home'),
        routes: [
          GoRoute(
            path: 'transaction/:id',
            builder: (_, state) => Text('tx ${state.pathParameters['id']}'),
          ),
        ],
      ),
      GoRoute(path: '/settings', builder: (_, _) => const Text('settings')),
    ],
  );

  testWidgets('reports each new screen as its route pattern', (tester) async {
    final reporter = FakeCrashReporter();
    final goRouter = router();
    addTearDown(goRouter.dispose);
    final tracker = ScreenTracker(reporter)..attach(goRouter);
    addTearDown(tracker.detach);
    await tester.pumpWidget(MaterialApp.router(routerConfig: goRouter));

    unawaited(goRouter.push('/transaction/8f3c-42'));
    await tester.pumpAndSettle();
    goRouter.go('/settings');
    await tester.pumpAndSettle();

    // The pattern, never the transaction's id.
    expect(reporter.screens, ['/', '/transaction/:id', '/settings']);
  });

  testWidgets('the same screen is reported once', (tester) async {
    final reporter = FakeCrashReporter();
    final goRouter = router();
    addTearDown(goRouter.dispose);
    final tracker = ScreenTracker(reporter)..attach(goRouter);
    addTearDown(tracker.detach);
    await tester.pumpWidget(MaterialApp.router(routerConfig: goRouter));

    goRouter.go('/settings');
    await tester.pumpAndSettle();
    goRouter.go('/settings');
    await tester.pumpAndSettle();

    expect(reporter.screens, ['/', '/settings']);
  });

  testWidgets('a detached tracker reports nothing more', (tester) async {
    final reporter = FakeCrashReporter();
    final goRouter = router();
    addTearDown(goRouter.dispose);
    final tracker = ScreenTracker(reporter)..attach(goRouter);
    await tester.pumpWidget(MaterialApp.router(routerConfig: goRouter));

    tracker.detach();
    goRouter.go('/settings');
    await tester.pumpAndSettle();

    expect(reporter.screens, ['/']);
  });
}
