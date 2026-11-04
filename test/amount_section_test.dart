import 'package:expense_tracker/features/transaction/presentation/widgets/amount_section.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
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
  }) => ProviderScope(
    overrides: [dataStoreProvider.overrideWithValue(FakeDataStore())],
    child: MaterialApp(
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
}
