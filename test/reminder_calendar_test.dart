import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/reminder/presentation/widgets/date_time_card.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';

/// The New reminder date picker: its month header overflowed the dialog
/// ("RenderFlex overflowed by 71 pixels on the right").
void main() {
  for (final locale in ['fr', 'en']) {
    for (final scale in [1.0, 1.3, 1.6]) {
      testWidgets('calendar fits, $locale, text x$scale', (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.reset);
        Intl.defaultLocale = locale;
        addTearDown(() => Intl.defaultLocale = null);

        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: MediaQuery.withClampedTextScaling(
              minScaleFactor: scale,
              maxScaleFactor: scale,
              child: Scaffold(
                body: DateTimeCard(onDateTap: (_) {}, onTimeTap: (_) {}),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(DateTimeRow).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // A year of months: long names ("septembre"), six-week months.
        for (var i = 0; i < 12; i++) {
          await tester.tap(find.byIcon(Icons.chevron_right).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        // The year picker, from the header.
        await tester.tap(find.byIcon(Icons.arrow_drop_down).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
