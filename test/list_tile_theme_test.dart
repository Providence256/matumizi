import 'package:matumizi/src/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The list tile theme once dropped the title colour: every ListTile title
  // (goal history, sheets) was drawn invisible.
  testWidgets('list tile titles have a visible colour in both themes', (
    tester,
  ) async {
    for (final (theme, expected) in [
      (AppTheme.lightTheme, Colors.black),
      (AppTheme.darkTheme, Colors.white),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: ListTile(title: Text('Titre'))),
        ),
      );
      // The app animates from one theme to the next.
      await tester.pumpAndSettle();
      final text = tester.widget<RichText>(
        find.descendant(
          of: find.text('Titre'),
          matching: find.byType(RichText),
        ),
      );
      expect(text.text.style?.color, expected);
    }
  });
}
