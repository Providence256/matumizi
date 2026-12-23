// Component themes check (plan, task 1.4): the date and time pickers and
// the dialogs, light and dark. The screen captures don't open them.
//
//   Baseline: flutter test test_regression/components_golden_test.dart --update-goldens
//   Check:    flutter test test_regression/components_golden_test.dart
//
// GOLDENS_DIR (environment) sets where the captures go. The dates are fixed
// (a past month, a future one) so that "today" never shows in a capture.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/dialog_actions.dart';
import 'package:matumizi/src/features/reminder/presentation/widgets/date_time_card.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/date_picker_section.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:iconsax/iconsax.dart';

import 'screens_golden_test.dart' show loadFonts;

final _goldens = Platform.environment['GOLDENS_DIR'] ?? 'goldens/components';

final _past = DateTime(2026, 3, 14);

/// Opens the picker or dialog from the page.
typedef _Opener = Future<void> Function(WidgetTester tester);

/// A button that runs [onPressed] with a context under the app's theme.
Widget _opener(void Function(BuildContext) onPressed) => Builder(
  builder: (context) => TextButton(
    onPressed: () => onPressed(context),
    child: const Text('open'),
  ),
);

Future<void> _tapOpen(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

final _cases = <String, (Widget, _Opener)>{
  // Transactions: the calendar_date_picker2 dialog.
  'date_calendar': (
    DatePickerSection(selectedDate: _past, onDateSelected: (_) {}),
    (tester) async {
      await tester.tap(find.byIcon(Iconsax.calendar_1));
      await tester.pumpAndSettle();
    },
  ),
  // Debts, goals, recurring: Material's date picker.
  'date_material': (
    _opener(
      (context) => showDatePicker(
        context: context,
        initialDate: _past,
        currentDate: DateTime(2000),
        firstDate: DateTime(2000),
        lastDate: DateTime(2076),
      ),
    ),
    _tapOpen,
  ),
  // Reminders: the reminder's time, typed in.
  'time_reminder': (
    DateTimeCard(
      timeLabel: const TimeOfDay(hour: 9, minute: 30),
      onDateTap: (_) {},
      onTimeTap: (_) {},
    ),
    (tester) async {
      await tester.tap(find.byIcon(Icons.access_time_rounded));
      await tester.pumpAndSettle();
    },
  ),
  // Daily reminder: Material's dial.
  'time_dial': (
    _opener(
      (context) => showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 9, minute: 30),
      ),
    ),
    _tapOpen,
  ),
  // Deletions: the app's own dialog.
  'dialog_custom': (
    _opener(
      (context) => showDialog<void>(
        context: context,
        builder: (_) => CustomAlertDialog(
          title: 'Supprimer la transaction ?',
          subTitle: 'Cette action est définitive.',
          icon: Iconsax.trash,
          actionTitle: 'Supprimer',
          onPressed: () {},
        ),
      ),
    ),
    _tapOpen,
  ),
  // Restore, edit name, lock, password: Material's AlertDialog.
  'dialog_alert': (
    _opener(
      (context) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Restaurer les données ?'),
          content: const Text(
            '42 éléments seront ajoutés. Les données déjà présentes sont '
            'gardées.',
          ),
          actions: [
            DialogActions(
              cancelLabel: 'Annuler',
              onCancel: () {},
              confirmLabel: 'Restaurer',
              onConfirm: () {},
            ),
          ],
        ),
      ),
    ),
    _tapOpen,
  ),
};

void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: (page, open)) in _cases.entries) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$name ${mode.name}', (tester) async {
        tester.view.physicalSize = const Size(1179, 2556);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: mode,
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SafeArea(
                child: Padding(padding: const EdgeInsets.all(24), child: page),
              ),
            ),
          ),
        );
        await open(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(Uri.file('$_goldens/${name}_${mode.name}.png')),
        );
      });
    }
  }
}
