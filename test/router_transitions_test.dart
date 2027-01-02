import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// go_router picks the page of a `GoRoute(builder: ...)` from the kind of
/// app it finds. go_router 18 looks for the MaterialApp of the new
/// material_ui package: under the app's MaterialApp (flutter/material) it
/// found none and used pages without any transition, and without the iOS
/// swipe back. This catches it if an update brings that back.
void main() {
  testWidgets('screens opened with builder: get Material pages', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Text('home'),
          routes: [
            GoRoute(
              path: 'details',
              builder: (context, state) => const Text('details'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    router.go('/details');
    await tester.pumpAndSettle();

    final route = ModalRoute.of(tester.element(find.text('details')))!;
    expect(route.settings, isA<MaterialPage<void>>());
  });
}
