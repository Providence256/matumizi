import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/sync/application/connection_status.dart';
import 'package:matumizi/src/features/sync/presentation/offline_badge.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';

import 'helpers/l10n.dart';

void main() {
  // testWidgets: its fake clock drives the timers.
  group('settledOnline', () {
    late StreamController<bool> source;
    late List<bool> seen;
    late StreamSubscription<bool> subscription;

    Future<void> start(WidgetTester tester) async {
      source = StreamController<bool>();
      seen = [];
      subscription = settledOnline(source.stream).listen(seen.add);
      addTearDown(subscription.cancel);
    }

    testWidgets('the cache answering first at start-up shows nothing', (
      tester,
    ) async {
      await start(tester);
      source.add(false);
      await tester.pump(const Duration(milliseconds: 800));
      source.add(true);
      await tester.pump(offlineDelay * 2);

      expect(seen, [true]);
    });

    testWidgets('offline for a few seconds: says so', (tester) async {
      await start(tester);
      source.add(true);
      source.add(false);
      await tester.pump(offlineDelay - const Duration(milliseconds: 100));
      expect(seen, [true]);

      await tester.pump(const Duration(milliseconds: 200));
      expect(seen, [true, false]);
    });

    testWidgets('back online: shows at once, once', (tester) async {
      await start(tester);
      source.add(false);
      await tester.pump(offlineDelay);
      source
        ..add(true)
        ..add(true);
      await tester.pump();

      expect(seen, [false, true]);
    });
  });

  Widget app(Stream<bool> online) => ProviderScope(
    overrides: [isOnlineProvider.overrideWith((ref) => online)],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Center(child: OfflineBadge())),
    ),
  );

  testWidgets('online: no badge', (tester) async {
    await tester.pumpWidget(app(Stream.value(true)));
    await tester.pumpAndSettle();
    expect(find.text(en.offlineBadge), findsNothing);
  });

  testWidgets('offline: a badge, explained to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(Stream.value(false)));
    await tester.pumpAndSettle();

    expect(find.text(en.offlineBadge), findsOneWidget);
    expect(find.bySemanticsLabel(en.offlineExplained), findsOneWidget);

    // A tap shows the whole explanation.
    await tester.tap(find.text(en.offlineBadge));
    await tester.pumpAndSettle();
    expect(find.text(en.offlineExplained), findsOneWidget);
    semantics.dispose();
  });
}
