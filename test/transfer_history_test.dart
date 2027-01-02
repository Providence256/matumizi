import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/transfer/data/transfer_repository.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_history_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:intl/intl.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
final cdf = Currency(code: 'CDF', name: 'Franc congolais', symbol: 'FC');

class FakeAccountRepository implements AccountRepository {
  @override
  List<Account> getAll() => [
    Account(
      id: 'a',
      name: 'Compte courant principal de la famille',
      currency: eur,
      balance: 0,
      iconName: AppAssets.moneyBag,
      iconColor: Colors.blue,
    ),
    Account(
      id: 'b',
      name: 'Épargne pour les vacances au Japon',
      currency: cdf,
      balance: 0,
      iconName: AppAssets.moneyBag,
      iconColor: Colors.teal,
    ),
  ];

  @override
  Stream<List<Account>> watchAll() => Stream.value(getAll());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => Intl.defaultLocale = 'fr');
  tearDown(() => Intl.defaultLocale = null);

  testWidgets('long account names and large amounts do not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final now = DateTime.now();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // The accounts list follows the app's language.
          appLocalizationsProvider.overrideWithValue(
            lookupAppLocalizations(const Locale('en')),
          ),
          accountsRepositoryProvider.overrideWithValue(FakeAccountRepository()),
          transferListProvider.overrideWith(
            (ref) => Stream.value([
              Transfer(
                id: '1',
                fromAccountId: 'a',
                toAccountId: 'b',
                fromCurrency: eur,
                toCurrency: cdf,
                amountFrom: 1234567.89,
                amountTo: 3456789012.5,
                date: now,
                comment: 'Mise de côté pour le voyage de l’été prochain',
              ),
              Transfer(
                id: '2',
                fromAccountId: 'b',
                toAccountId: 'deleted',
                fromCurrency: cdf,
                toCurrency: cdf,
                amountFrom: 50000,
                amountTo: 50000,
                date: now.subtract(const Duration(days: 1)),
              ),
            ]),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TransferHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // A RenderFlex overflow ("right overflowed by …") would be reported here.
    expect(tester.takeException(), isNull);
    expect(find.text("Aujourd'hui"), findsOneWidget);
    expect(find.text('Hier'), findsOneWidget);

    // The detail sheet too.
    // The row (the name is also on the summary card, above it).
    await tester.tap(find.text('Compte courant principal de la famille').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
