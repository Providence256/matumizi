import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/amount_section.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => usd;
}

void main() {
  late TextEditingController amount;
  late TextEditingController reference;

  setUp(() {
    amount = TextEditingController();
    reference = TextEditingController();
  });

  Widget section({
    Currency? currency,
    Currency? accountCurrency,
    double? referenceAmount,
    bool autoFillReference = true,
    DateTime? ratesDate,
  }) => ProviderScope(
    overrides: [dataStoreProvider.overrideWithValue(FakeDataStore())],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AmountSection(
          amountController: amount,
          referenceAmountController: reference,
          currency: currency,
          accountCurrency: accountCurrency,
          needsConversion: true,
          referenceAmount: referenceAmount,
          autoFillReference: autoFillReference,
          ratesDate: ratesDate,
          onAmountChanged: (_) {},
          onReferenceAmountChanged: (_) {},
        ),
      ),
    ),
  );

  testWidgets('choosing the first currency keeps the typed amount', (
    tester,
  ) async {
    await tester.pumpWidget(section());
    amount.text = '42.00';

    await tester.pumpWidget(section(currency: usd, accountCurrency: usd));
    await tester.pump();

    expect(amount.text, '42.00');
  });

  testWidgets('changing an already chosen currency clears amounts', (
    tester,
  ) async {
    await tester.pumpWidget(section(currency: usd, accountCurrency: usd));
    amount.text = '42.00';

    await tester.pumpWidget(section(currency: eur, accountCurrency: usd));
    await tester.pump();

    expect(amount.text, isEmpty);
  });

  testWidgets('edit mode keeps the recorded converted amount', (tester) async {
    reference.text = '11.50';
    await tester.pumpWidget(
      section(currency: eur, accountCurrency: usd, autoFillReference: false),
    );

    // Rates load: today's value would be 10.80.
    await tester.pumpWidget(
      section(
        currency: eur,
        accountCurrency: usd,
        referenceAmount: 10.8,
        autoFillReference: false,
      ),
    );
    await tester.pump();
    expect(reference.text, '11.50');

    // Once allowed (the user changed the amount), it follows the rate.
    await tester.pumpWidget(
      section(currency: eur, accountCurrency: usd, referenceAmount: 21.6),
    );
    await tester.pump();
    expect(reference.text, '21.60');
  });

  testWidgets('old rates (offline): their day is said under the conversion', (
    tester,
  ) async {
    await tester.pumpWidget(section(currency: eur, accountCurrency: usd));
    expect(find.textContaining('offline'), findsNothing);

    await tester.pumpWidget(
      section(
        currency: eur,
        accountCurrency: usd,
        ratesDate: DateTime(2026, 12, 12),
      ),
    );
    expect(find.text('Rates from Dec 12, 2026 (offline)'), findsOneWidget);
  });
}
