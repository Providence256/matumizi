import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/category/presentation/add_category_screen.dart';
import 'package:matumizi/src/features/category/presentation/category_args.dart';
import 'package:matumizi/src/features/category/presentation/widgets/category_color_modal_sheet.dart';
import 'package:matumizi/src/features/category/presentation/widgets/change_icon_modal.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/utils/id_generator.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:toastification/toastification.dart';

class FakeCategoryRepository implements CategoryRepository {
  final saved = <Category>[];

  @override
  Future<void> addOrEditCategory(Category category) async =>
      saved.add(category);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Like the transaction form: a sheet on the root navigator holding its own
/// navigator (the category list, then the creation screen on top).
Widget transactionFlow(FakeCategoryRepository repo, TransactionType type) {
  return ProviderScope(
    overrides: [
      categoryRepositoryProvider.overrideWithValue(repo),
      idGeneratorProvider.overrideWithValue(() => 'new-id'),
    ],
    child: ToastificationWrapper(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showCupertinoModalBottomSheet<void>(
                context: context,
                useRootNavigator: true,
                builder: (_) => Navigator(
                  onGenerateRoute: (_) => MaterialPageRoute(
                    builder: (context) => Scaffold(
                      body: Column(
                        children: [
                          const Text('category list'),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AddCategoryScreen(
                                  args: CategoryArgs(type: type),
                                ),
                              ),
                            ),
                            child: const Text('create'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('open picker'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> openCreation(WidgetTester tester) async {
  // A phone screen.
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.tap(find.text('open picker'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('create'));
  await tester.pumpAndSettle();
}

/// The icon shown in the "Category icon" field.
String shownIcon(WidgetTester tester) {
  final picture = tester.widget<SvgPicture>(
    find.descendant(
      of: find.byType(AddCategoryScreen),
      matching: find.byType(SvgPicture),
    ),
  );
  return (picture.bytesLoader as SvgAssetLoader).assetName;
}

void main() {
  testWidgets('picking an icon and a colour updates the form and keeps the '
      'screen open', (tester) async {
    final repo = FakeCategoryRepository();
    await tester.pumpWidget(transactionFlow(repo, TransactionType.expense));
    await openCreation(tester);

    final icon = AppAssets.allCategoriesICons[3];
    await tester.tap(find.text('Category icon').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(SelectCategoryIcon),
        matching: find.byWidgetPredicate(
          (w) =>
              w is SvgPicture &&
              (w.bytesLoader as SvgAssetLoader).assetName == icon,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChangeIconModal), findsNothing);
    expect(find.byType(AddCategoryScreen), findsOneWidget);
    expect(shownIcon(tester), icon);

    final color = AppColors.allColors[4];
    await tester.tap(find.text('Category color').last);
    await tester.pumpAndSettle();
    final swatches = find.descendant(
      of: find.byType(CategoryColorModalSheet),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(swatches.at(4));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryColorModalSheet), findsNothing);
    expect(find.byType(AddCategoryScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Gym');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(repo.saved.single.iconName, icon);
    expect(repo.saved.single.iconColor, color);
    expect(repo.saved.single.categoryType, TransactionType.expense);
    // Back to the category list, still inside the picker.
    expect(find.byType(AddCategoryScreen), findsNothing);
    expect(find.text('category list'), findsOneWidget);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  });

  testWidgets('a category created from an income starts as an income', (
    tester,
  ) async {
    final repo = FakeCategoryRepository();
    await tester.pumpWidget(transactionFlow(repo, TransactionType.income));
    await openCreation(tester);

    await tester.enterText(find.byType(TextField), 'Bonus');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(repo.saved.single.categoryType, TransactionType.income);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  });

  testWidgets('choosing a colour is felt, shown, then the sheet closes', (
    tester,
  ) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    await tester.pumpWidget(
      transactionFlow(FakeCategoryRepository(), TransactionType.expense),
    );
    await openCreation(tester);
    await tester.tap(find.text('Category color').last);
    await tester.pumpAndSettle();

    final swatch = find.byType(ColorSwatchButton).at(2);
    await tester.tap(swatch);
    await tester.pump();

    expect(haptics, ['HapticFeedbackType.selectionClick']);
    expect(tester.widget<ColorSwatchButton>(swatch).isSelected, isTrue);
    // Still open during the short pause, closed after.
    expect(find.byType(CategoryColorModalSheet), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(CategoryColorModalSheet), findsNothing);
  });
}
