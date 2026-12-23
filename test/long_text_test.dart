import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'dart:typed_data';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_card_carousel.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_bank_card.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/category/domain/default_categories.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:matumizi/src/features/home/data/amounts_visibility_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import 'helpers/l10n.dart';

/// A small phone with the text size raised to 130 % ([textScale]), in
/// French: where labels used to break in the middle of words.
Future<void> pumpFrench(
  WidgetTester tester,
  Widget child, {
  double textScale = 1.3,
}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 720),
        textScaler: TextScaler.linear(textScale),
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

  testWidgets('at 200 %, a word too long for its place shrinks instead of '
      'being cut', (tester) async {
    await pumpFrench(
      tester,
      const Center(
        child: SizedBox(
          width: 80,
          child: Column(
            children: [
              WordSafeText('Sombre'),
              WordSafeText('Rappels d\'abonnements et de dettes'),
              Text('Clair'),
            ],
          ),
        ),
      ),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(lines(tester, 'Sombre'), 1);
    // Words that fit keep the phone's size.
    expect(tester.getSize(find.text('Clair')).height, greaterThan(28));
    // The longest word fits on its line: nothing goes past 80 px.
    expect(
      tester.getSize(find.text('Rappels d\'abonnements et de dettes')).width,
      lessThanOrEqualTo(80),
    );
  });

  testWidgets('at 200 %, the account card still holds its text', (
    tester,
  ) async {
    final preferences = await tester.runAsync(
      () => Hive.openBox<String>(
        'p${DateTime.now().microsecondsSinceEpoch}',
        bytes: Uint8List(0),
      ),
    );
    await pumpFrench(
      tester,
      ProviderScope(
        overrides: [
          amountsVisibilityRepositoryProvider.overrideWithValue(
            AmountsVisibilityRepository(preferences!),
          ),
        ],
        child: SizedBox(
          height: AccountCardCarousel.height,
          child: AccountBankCard(
            account: Account(
              id: 'main',
              name: 'Compte principal',
              currency: Currency(code: 'EUR', name: 'Euro', symbol: '€'),
              balance: 1234567.89,
              iconName: AppAssets.moneyBag,
              iconColor: Colors.blue,
              isDefault: true,
            ),
          ),
        ),
      ),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('an account name is not cut by a large balance', (tester) async {
    final preferences = await tester.runAsync(
      () => Hive.openBox<String>(
        'p${DateTime.now().microsecondsSinceEpoch}',
        bytes: Uint8List(0),
      ),
    );
    await pumpFrench(
      tester,
      ProviderScope(
        overrides: [
          amountsVisibilityRepositoryProvider.overrideWithValue(
            AmountsVisibilityRepository(preferences!),
          ),
        ],
        child: SizedBox(
          height: AccountCardCarousel.height,
          child: AccountBankCard(
            account: Account(
              id: 'main',
              name: 'Compte principal',
              currency: Currency(code: 'EUR', name: 'Euro', symbol: '€'),
              balance: 1234567.89,
              iconName: AppAssets.moneyBag,
              iconColor: Colors.blue,
              isDefault: true,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    // The name has its own line (it used to get a few pixels next to the
    // balance and read "Compt / e princ / ipal").
    final name = tester.getSize(find.text('Compte principal'));
    expect(name.width, greaterThan(200));
    expect(lines(tester, 'Compte principal'), 1);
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
