import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/features/account/presentation/widgets/account_container.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/category/domain/default_categories.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import 'helpers/l10n.dart';

/// A small phone with the text size raised to 130 %, in French: where
/// labels used to break in the middle of words.
Future<void> pumpFrench(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 720),
        textScaler: TextScaler.linear(1.3),
      ),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Rendered lines of a Text: more than one means it wrapped.
int lines(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final line = paragraph.getFullHeightForCaret(const TextPosition(offset: 0));
  return (paragraph.size.height / line).round();
}

void main() {
  testWidgets('dialog buttons never cut "Déconnexion" in two', (tester) async {
    await pumpFrench(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => CustomAlertDialog(
              title: fr.logoutTitle,
              subTitle: fr.logoutConfirm,
              icon: Iconsax.logout,
              actionTitle: fr.logout,
              onPressed: () {},
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(lines(tester, fr.logout), 1);
    expect(lines(tester, fr.cancel), 1);
  });

  testWidgets('a long confirm label stacks the buttons', (tester) async {
    await pumpFrench(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => CustomAlertDialog(
              title: fr.deleteMyAccount,
              subTitle: fr.deleteAccountWarning,
              icon: Iconsax.trash,
              actionTitle: fr.deleteForever,
              onPressed: () {},
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Full width, one above the other.
    final confirm = tester.getRect(find.text(fr.deleteForever));
    final cancel = tester.getRect(find.text(fr.cancel));
    expect(confirm.bottom, lessThan(cancel.top));
  });

  testWidgets('an account name is not cut by a large balance', (tester) async {
    await pumpFrench(
      tester,
      AccountContainer(
        account: Account(
          id: 'main',
          name: 'Compte principal',
          currency: Currency(code: 'EUR', name: 'Euro', symbol: '€'),
          balance: 1234567.89,
          iconName: AppAssets.moneyBag,
          iconColor: Colors.blue,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    // The name gets the card's width (it used to get a few pixels next to
    // the balance and read "Compt / e princ / ipal").
    final name = tester.getSize(find.text('Compte principal'));
    expect(name.width, greaterThan(200));
    expect(lines(tester, 'Compte principal'), lessThanOrEqualTo(2));
  });

  group('starting categories follow the app language', () {
    final english = defaultCategories(en);

    test('shown in the current language until renamed', () {
      final groceries = english[1];
      expect(groceries.title, 'Groceries');
      expect(groceries.displayTitle(fr), fr.categoryGroceries);
      expect(groceries.displayTitle(en), 'Groceries');

      final renamed = Category(
        id: groceries.id,
        title: 'Marché',
        iconName: groceries.iconName,
        iconColor: groceries.iconColor,
        categoryType: TransactionType.expense,
      );
      expect(renamed.displayTitle(en), 'Marché');
    });

    test('found by their name in any language', () {
      final groceries = defaultCategories(fr)[1];
      expect(groceries.searchableTitle(), contains('Groceries'));
      expect(groceries.searchableTitle(), contains(fr.categoryGroceries));
    });
  });
}
