import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:matumizi/src/constants/ui_ids.dart';
import 'package:matumizi/src/features/sync/application/connection_status.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/routing/animated_branch_container.dart';
import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/routing/branch_root.dart';
import 'package:matumizi/src/routing/scaffold_with_nested_navigation.dart';
import 'package:matumizi/src/theme/app_theme.dart';

import 'helpers/l10n.dart';

/// A tab's main screen, with links to screens of its own tab.
class _Main extends StatelessWidget {
  const _Main(this.name, {this.links = const []});

  final String name;
  final List<String> links;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      children: [
        Text('main $name'),
        for (final link in links)
          TextButton(
            onPressed: () => context.openDetail(link),
            child: Text('open $link'),
          ),
      ],
    ),
  );
}

class _Detail extends StatelessWidget {
  const _Detail(this.name, {this.links = const []});

  final String name;
  final List<String> links;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Column(
      children: [
        Text('detail $name'),
        for (final link in links)
          TextButton(
            onPressed: () => context.openDetail(link),
            child: Text('open $link'),
          ),
      ],
    ),
  );
}

/// The app's tabs as the router builds them (`app_router.dart`): Home,
/// Overview (no left column), Wallet and Profile; on a [tablet], the screens
/// opened from a tab stay in it.
GoRouter _router({required bool tablet}) {
  final root = GlobalKey<NavigatorState>();
  final inTab = tablet ? null : root;
  // Like Home's cards: debts and accounts belong to the Profile tab.
  const home = _Main(
    'home',
    links: ['transactions', 'transaction', 'debts', 'accounts'],
  );
  const wallet = _Main('wallet');
  const profile = _Main('profile', links: ['accounts', 'debts']);
  GoRoute detail(String name, {List<String> links = const []}) => GoRoute(
    parentNavigatorKey: inTab,
    path: name,
    name: name,
    builder: (_, _) => _Detail(name, links: links),
  );
  return GoRouter(
    navigatorKey: root,
    initialLocation: '/profile',
    routes: [
      StatefulShellRoute(
        builder: (context, state, shell) => ScaffoldWithNestedNavigation(
          navigationShell: shell,
          listPanes: const [home, null, wallet, profile],
        ),
        navigatorContainerBuilder: (context, shell, children) =>
            AnimatedBranchContainer(
              currentIndex: shell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const BranchRoot(child: home),
                // The list of all transactions, and a transaction opened from Home
                // or from that list.
                routes: [
                  detail('transactions', links: ['transaction']),
                  detail('transaction'),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/overview',
                builder: (_, _) => const _Main('overview'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                builder: (_, _) => const BranchRoot(child: wallet),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const BranchRoot(child: profile),
                routes: [detail('accounts'), detail('debts')],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

void main() {
  Future<GoRouter> pumpAt(
    WidgetTester tester,
    Size points, {
    required bool tablet,
  }) async {
    tester.view.physicalSize = points * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final router = _router(tablet: tablet);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(true))],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('AppLayout.forSize', () {
    test('phones, tablets in one column, tablets in two', () {
      // A phone, upright and on its side.
      expect(AppLayout.forSize(const Size(393, 852)), AppLayout.compact);
      expect(AppLayout.forSize(const Size(852, 393)), AppLayout.compact);
      // iPad mini upright: a rail, one column.
      expect(AppLayout.forSize(const Size(744, 1133)), AppLayout.medium);
      // 11" iPad, upright and on its side: two columns.
      expect(AppLayout.forSize(const Size(834, 1194)), AppLayout.expanded);
      expect(AppLayout.forSize(const Size(1194, 834)), AppLayout.expanded);
    });
  });

  testWidgets('a phone keeps the tab bar, screens cover it', (tester) async {
    await pumpAt(tester, const Size(393, 852), tablet: false);

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('main profile'), findsOneWidget);

    await tap(tester, 'open accounts');
    expect(find.text('detail accounts'), findsOneWidget);
    // Over the tabs, as before.
    expect(find.byType(BottomNavigationBar), findsNothing);
  });

  group('two columns (11" iPad on its side)', () {
    const ipad = Size(1194, 834);

    testWidgets('the main screen on the left, nothing open on the right', (
      tester,
    ) async {
      await pumpAt(tester, ipad, tablet: true);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(find.text('main profile'), findsOneWidget);
      expect(find.text(en.emptyDetailPane), findsOneWidget);
      // The left column is a phone's width.
      expect(
        tester.getSize(find.byType(ListView).first).width,
        AppLayout.listWidth,
      );
    });

    testWidgets('a screen opens on the right, the next one replaces it', (
      tester,
    ) async {
      await pumpAt(tester, ipad, tablet: true);

      await tap(tester, 'open accounts');
      expect(find.text('main profile'), findsOneWidget);
      expect(find.text('detail accounts'), findsOneWidget);
      expect(find.text(en.emptyDetailPane), findsNothing);
      final detail = tester.getRect(find.text('detail accounts'));
      expect(
        detail.left,
        greaterThan(AppLayout.railWidth + AppLayout.listWidth),
      );

      await tap(tester, 'open debts');
      expect(find.text('detail debts'), findsOneWidget);
      expect(find.text('detail accounts'), findsNothing);

      // Back closes it: the accounts don't come back.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(en.emptyDetailPane), findsOneWidget);
      expect(find.text('detail accounts'), findsNothing);
    });

    testWidgets('each tab keeps its own screens', (tester) async {
      await pumpAt(tester, ipad, tablet: true);
      await tap(tester, 'open accounts');

      await tap(tester, en.homeTitle);
      expect(find.text('main home'), findsOneWidget);
      expect(find.text(en.emptyDetailPane), findsOneWidget);
      await tap(tester, 'open transactions');
      expect(find.text('detail transactions'), findsOneWidget);

      await tap(tester, en.profileTitle);
      expect(find.text('main profile'), findsOneWidget);
      expect(find.text('detail accounts'), findsOneWidget);
    });

    testWidgets('a screen of another tab opens on the right too', (
      tester,
    ) async {
      await pumpAt(tester, ipad, tablet: true);
      await tap(tester, en.homeTitle);

      // Home's cards open screens of the Profile tab.
      await tap(tester, 'open debts');
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.selectedIndex, 0);
      expect(find.text('main home'), findsOneWidget);
      expect(find.text('detail debts'), findsOneWidget);

      await tap(tester, 'open accounts');
      expect(find.text('detail accounts'), findsOneWidget);
      expect(find.text('detail debts'), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(en.emptyDetailPane), findsOneWidget);
      // The Profile tab was left alone.
      await tap(tester, en.profileTitle);
      expect(find.text(en.emptyDetailPane), findsOneWidget);
    });

    testWidgets('a transaction opened from the list on the right piles up', (
      tester,
    ) async {
      await pumpAt(tester, ipad, tablet: true);
      await tap(tester, en.homeTitle);

      // From Home, on the left: replaces the list on the right.
      await tap(tester, 'open transactions');
      // Home's own link (the list on the right has one too).
      await tester.tap(
        find.descendant(
          of: find.byType(ListView),
          matching: find.text('open transaction'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('detail transaction'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(en.emptyDetailPane), findsOneWidget);

      // From the list, on the right: over the list, back returns to it.
      await tap(tester, 'open transactions');
      // The list's own link (Home, on the left, has one too).
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('detail transactions'),
            matching: find.byType(Column),
          ),
          matching: find.text('open transaction'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('detail transaction'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('detail transactions'), findsOneWidget);
    });

    testWidgets('Overview, without a list, takes both columns', (tester) async {
      await pumpAt(tester, ipad, tablet: true);

      await tap(tester, en.overviewTitle);
      expect(find.text('main overview'), findsOneWidget);
      expect(find.text('main profile'), findsNothing);
      expect(find.text(en.emptyDetailPane), findsNothing);
      expect(
        tester.getSize(find.byType(ListView).last).width,
        AppLayout.maxContentWidth,
      );
    });

    testWidgets('screen readers reach the rail and both columns', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAt(tester, ipad, tablet: true);
      await tap(tester, 'open accounts');

      // The right column's screens must not hide what is painted before
      // them (their modal barrier blocks the semantics of earlier nodes).
      expect(find.bySemanticsIdentifier(UiIds.tabHome), findsOneWidget);
      expect(find.bySemanticsIdentifier(UiIds.newTransaction), findsOneWidget);
      expect(find.bySemanticsLabel('main profile'), findsOneWidget);
      expect(find.bySemanticsLabel('detail accounts'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the rail opens a new transaction', (tester) async {
      await pumpAt(tester, ipad, tablet: true);

      expect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byType(NewTransactionButton),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('one column next to the rail (iPad mini upright)', (
    tester,
  ) async {
    await pumpAt(tester, const Size(744, 1133), tablet: true);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('main profile'), findsOneWidget);
    expect(find.text(en.emptyDetailPane), findsNothing);

    await tap(tester, 'open accounts');
    expect(find.text('detail accounts'), findsOneWidget);
    // In the tab, next to the rail.
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('main profile'), findsOneWidget);
  });

  testWidgets('turning the iPad keeps the open screen', (tester) async {
    final router = await pumpAt(tester, const Size(744, 1133), tablet: true);
    unawaited(router.push('/profile/accounts'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(1133, 744) * 2;
    await tester.pumpAndSettle();

    expect(find.text('main profile'), findsOneWidget);
    expect(find.text('detail accounts'), findsOneWidget);
  });
}
