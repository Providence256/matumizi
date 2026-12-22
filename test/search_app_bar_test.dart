import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/common_widgets/search_app_bar.dart';
import 'package:matumizi/src/localization/app_localizations.dart';

void main() {
  late TextEditingController controller;
  late List<String> changes;

  Future<void> pump(WidgetTester tester) async {
    controller = TextEditingController();
    addTearDown(controller.dispose);
    changes = [];
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Scaffold(body: Text('previous')),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: SearchAppBar(
            title: 'Currency',
            hint: 'Search',
            controller: controller,
            onChanged: changes.add,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the search button opens a focused field over the title', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byType(IconButton).last);
    await tester.pump(SearchAppBar.duration ~/ 2);
    // Mid-animation: the field is growing while the title fades.
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Currency'), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Currency'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode?.hasFocus ?? true, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('the cross closes and clears the search', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(IconButton).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'eur');

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Currency'), findsOneWidget);
    expect(controller.text, isEmpty);
    expect(changes, ['eur', '']);
  });

  testWidgets('back closes the search before leaving the screen', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(IconButton).last);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Currency'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('previous'), findsOneWidget);
  });
}
