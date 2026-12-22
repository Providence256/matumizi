import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/category/presentation/select_category_screen.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/category_card.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/search_text.dart';

Category category(String id, String title, {TransactionType? type}) => Category(
  id: id,
  title: title,
  iconName: AppAssets.food,
  iconColor: Colors.green,
  categoryType: type ?? TransactionType.expense,
);

final categories = [
  category('food', 'Food'),
  category('cafe', 'Café'),
  category('rent', 'Rent'),
  category('salary', 'Salary', type: TransactionType.income),
];

Future<void> pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoriesListProvider.overrideWith((ref) => Stream.value(categories)),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: SelectCategoryScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Names of the category cards shown (the "Create" tile excluded).
List<String> shown(WidgetTester tester) => tester
    .widgetList<CategoryCard>(find.byType(CategoryCard))
    .map((c) => c.label)
    .toList();

void main() {
  testWidgets('typing filters the categories of the transaction type', (
    tester,
  ) async {
    await pump(tester);
    expect(shown(tester), ['Food', 'Café', 'Rent']);

    await tester.enterText(find.byType(TextField), 're');
    await tester.pump();
    expect(shown(tester), ['Rent']);

    // Case and accents ignored.
    await tester.enterText(find.byType(TextField), 'CAFE');
    await tester.pump();
    expect(shown(tester), ['Café']);
  });

  testWidgets('no match: a message, and "Create" is still offered', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();

    expect(shown(tester), isEmpty);
    expect(find.text('No category matches your search'), findsOneWidget);
    expect(find.byType(CreateCategoryButton), findsOneWidget);
  });

  testWidgets('the cross clears the search', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 're');
    await tester.pump();

    await tester.tap(
      find.descendant(
        of: find.byType(TextField),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pump();

    expect(shown(tester), ['Food', 'Café', 'Rent']);
    expect(find.text('re'), findsNothing);
  });

  test('search ignores case, accents and surrounding spaces', () {
    expect(foldForSearch(' Épargne '), 'epargne');
    expect(matchesSearch('Café', 'cafe'), isTrue);
    expect(matchesSearch('Cœur', 'coeur'), isTrue);
    expect(matchesSearch('Rent', ''), isTrue);
    expect(matchesSearch('Rent', 'food'), isFalse);
  });
}
