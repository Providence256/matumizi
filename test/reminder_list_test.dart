import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/presentation/widgets/reminder_card.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';

/// Thursday 11 March 2027, 09:30.
Reminder reminder(FrequencyOptions option) => Reminder(
  id: option.name,
  name: 'Payer la facture d\'eau',
  option: option,
  date: DateTime(2027, 3, 11),
  time: const TimeOfDay(hour: 9, minute: 30),
  comment: 'Avant le 15',
  isActive: true,
);

Widget app(Widget child) => MaterialApp(
  locale: const Locale('fr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.lightTheme,
  home: Scaffold(body: child),
);

void main() {
  setUp(() => Intl.defaultLocale = 'fr');
  tearDown(() => Intl.defaultLocale = null);

  testWidgets('one line of when, with only what fits the frequency', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );

    String line(FrequencyOptions option) =>
        reminderSchedule(context, reminder(option));
    expect(line(FrequencyOptions.once), '11 mars 2027 · 09:30');
    expect(line(FrequencyOptions.daily), 'Chaque jour · 09:30');
    expect(line(FrequencyOptions.weekly), 'Chaque semaine · jeudi · 09:30');
    expect(line(FrequencyOptions.monthly), 'Chaque mois · le 11 · 09:30');
  });

  testWidgets('a row shows the name and when, not the note', (tester) async {
    await tester.pumpWidget(
      app(
        ReminderGroup(
          children: [
            ReminderCard(
              reminder: reminder(FrequencyOptions.daily),
              onToggle: () {},
              onDelete: () {},
              onTap: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.text('Payer la facture d\'eau'), findsOneWidget);
    expect(find.text('Chaque jour · 09:30'), findsOneWidget);
    expect(find.text('Avant le 15'), findsNothing);
  });
}
