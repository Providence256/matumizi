import 'package:expense_tracker/features/onboarding/presentation/onboarding_screen.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/l10n.dart';

void main() {
  testWidgets('Next shows the second page, then Let us start signs in', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const OnboardingScreen()),
        GoRoute(
          path: '/auth',
          name: AppRoute.authentication.name,
          builder: (_, _) => const Scaffold(body: Text('sign in')),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(en.onboardingTitle1), findsOneWidget);
    await tester.tap(find.text(en.next));
    await tester.pumpAndSettle();
    expect(find.text(en.onboardingTitle2), findsOneWidget);

    await tester.tap(find.text(en.letsStart));
    await tester.pumpAndSettle();
    expect(find.text('sign in'), findsOneWidget);
  });
}
