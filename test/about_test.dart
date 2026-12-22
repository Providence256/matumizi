import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/common_widgets/linked_text.dart';
import 'package:matumizi/src/features/about/data/app_version.dart';
import 'package:matumizi/src/features/about/data/link_launcher.dart';
import 'package:matumizi/src/features/about/domain/app_links.dart';
import 'package:matumizi/src/features/about/presentation/about_screen.dart';
import 'package:matumizi/src/features/authentication/presentation/widgets/legal_notice.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:toastification/toastification.dart';

/// Records the links instead of opening them.
class FakeLinkLauncher extends LinkLauncher {
  FakeLinkLauncher({this.works = true});

  /// False: as on a phone with no app to open the link.
  final bool works;
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return works;
  }
}

void main() {
  late FakeLinkLauncher links;

  setUp(() => links = FakeLinkLauncher());

  Widget app(Widget home, {Locale locale = const Locale('en')}) =>
      ProviderScope(
        overrides: [
          linkLauncherProvider.overrideWithValue(links),
          appVersionProvider.overrideWith((ref) async => '1.2.0 (7)'),
        ],
        child: ToastificationWrapper(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: home),
          ),
        ),
      );

  group('About screen', () {
    for (final width in [320.0, 412.0]) {
      testWidgets('fits at ${width.toInt()} px and shows the version', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(app(const AboutScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Version 1.2.0 (7)'), findsOneWidget);
        expect(find.text(AppLinks.publisher), findsOneWidget);
      });
    }

    testWidgets('opens the legal pages in the English version', (tester) async {
      await tester.pumpWidget(app(const AboutScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Privacy policy'));
      await tester.tap(find.text('Terms of use'));
      await tester.pumpAndSettle();

      expect(links.opened, [
        Uri.parse('${AppLinks.site}/en/privacy/'),
        Uri.parse('${AppLinks.site}/en/terms/'),
      ]);
    });

    testWidgets('opens the French pages for French speakers', (tester) async {
      await tester.pumpWidget(
        app(const AboutScreen(), locale: const Locale('fr')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Politique de confidentialité'));
      await tester.tap(find.text("Conditions d'utilisation"));
      await tester.pumpAndSettle();

      expect(links.opened, [
        Uri.parse('${AppLinks.site}/confidentialite/'),
        Uri.parse('${AppLinks.site}/conditions/'),
      ]);
    });

    testWidgets('writes to support with the version in the subject', (
      tester,
    ) async {
      await tester.pumpWidget(app(const AboutScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Contact support'));
      await tester.pumpAndSettle();

      final mail = links.opened.single;
      expect(mail.scheme, 'mailto');
      expect(mail.path, AppLinks.supportEmail);
      expect(mail.query, 'subject=Matumizi%201.2.0%20(7)');
    });

    testWidgets('without a mail app, gives the address to write to', (
      tester,
    ) async {
      links = FakeLinkLauncher(works: false);
      await tester.pumpWidget(app(const AboutScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Contact support'));
      // Toasts are inserted asynchronously.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        find.text(
          'No mail app found. Write to us at ${AppLinks.supportEmail}.',
        ),
        findsOneWidget,
      );
      // Lets the toast close before the test ends.
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
    });

    testWidgets('credits the exchange rate source with a link', (tester) async {
      await tester.pumpWidget(app(const AboutScreen()));
      await tester.pumpAndSettle();

      await tester.tapOnText(find.textRange.ofSubstring('Rates By Exchange'));
      expect(links.opened, [AppLinks.ratesSource]);
    });

    testWidgets('lists the licences', (tester) async {
      await tester.pumpWidget(app(const AboutScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Licenses'));
      await tester.pumpAndSettle();

      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  group('sign-in legal notice', () {
    testWidgets('links the terms and the privacy policy', (tester) async {
      await tester.pumpWidget(app(const LegalNotice()));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'By continuing, you accept the terms of use and the privacy policy.',
          findRichText: true,
        ),
        findsOneWidget,
      );

      // One word of each link: with the test font, tapOnText found no spot
      // to tap in the whole phrase "terms of use".
      await tester.tapOnText(find.textRange.ofSubstring('terms'));
      await tester.tapOnText(find.textRange.ofSubstring('privacy'));
      expect(links.opened, [
        Uri.parse('${AppLinks.site}/en/terms/'),
        Uri.parse('${AppLinks.site}/en/privacy/'),
      ]);
    });

    testWidgets('keeps the links where the translation puts them', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const LegalNotice(), locale: const Locale('fr')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          "En continuant, vous acceptez les conditions d'utilisation et la "
          'politique de confidentialité.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      await tester.tapOnText(find.textRange.ofSubstring('politique'));
      expect(links.opened, [Uri.parse('${AppLinks.site}/confidentialite/')]);
    });
  });

  testWidgets('LinkedText follows the word order of the sentence', (
    tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LinkedText(
          // A language where the second link comes first.
          sentence: (m) => '${m[1]} before ${m[0]}',
          links: [
            TextLink('one', () => tapped.add('one')),
            TextLink('two', () => tapped.add('two')),
          ],
        ),
      ),
    );

    expect(find.text('two before one', findRichText: true), findsOneWidget);
    await tester.tapOnText(find.textRange.ofSubstring('two'));
    expect(tapped, ['two']);
  });
}
