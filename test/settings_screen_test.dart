import 'dart:typed_data';

import 'package:matumizi/src/features/settings/data/notification_settings_repository.dart';
import 'package:matumizi/src/features/settings/presentation/settings_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() =>
      Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
}

void main() {
  late Box<bool> flags;

  // In-memory box: writes on disk never complete inside testWidgets' fake
  // clock, which would hang the test.
  setUp(() async {
    flags = await Hive.openBox<bool>(
      'flags${DateTime.now().microsecondsSinceEpoch}',
      bytes: Uint8List(0),
    );
  });

  tearDown(() => flags.close());

  Widget app() => ProviderScope(
    overrides: [
      dataStoreProvider.overrideWithValue(FakeDataStore()),
      notificationSettingsRepositoryProvider.overrideWithValue(
        NotificationSettingsRepository(flags),
      ),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(),
    ),
  );

  for (final width in [320.0, 360.0, 412.0]) {
    testWidgets('no overflow at ${width.toInt()} px', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Weekly recap (Sun 7 PM)'), findsOneWidget);
      // Removed: they did nothing.
      expect(find.text('Pin'), findsNothing);
      expect(find.text('Personalization'), findsNothing);
      expect(find.text('Appearance'), findsOneWidget);
    });
  }

  testWidgets('switches toggle the settings', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final alertsSwitch = find.byType(Switch).first;
    expect(tester.widget<Switch>(alertsSwitch).value, isTrue);

    await tester.tap(alertsSwitch);
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(alertsSwitch).value, isFalse);
    expect(flags.get(NotificationSettingsRepository.budgetAlertsKey), isFalse);
  });
}
