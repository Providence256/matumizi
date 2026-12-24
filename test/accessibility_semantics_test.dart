import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/lock/domain/pin.dart';
import 'package:matumizi/src/features/lock/presentation/widgets/pin_pad.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_filter_bar.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_type_selector.dart';
import 'package:matumizi/src/features/transfer/presentation/new_tranfer_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/theme/app_theme.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:hive/hive.dart';

import '../test_regression/screens_golden_test.dart' show amaniAuth, seed;
import 'helpers/l10n.dart';

/// What screen readers (VoiceOver, TalkBack) are told about the controls
/// that are only drawn: a sliding thumb, filled dots, coloured pills.
void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('type selector: two exclusive choices, the chosen one said', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        child: wrap(
          TransactionTypeSelector(
            value: TransactionType.expense,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text(en.typeExpense)),
      isSemantics(
        label: en.typeExpense,
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text(en.typeIncome)),
      isSemantics(label: en.typeIncome, isButton: true, isSelected: false),
    );
    semantics.dispose();
  });

  testWidgets('filter pills: buttons, selected while they filter', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      wrap(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilterChipButton(
              icon: Icons.wallet,
              label: 'Accounts (2)',
              active: true,
              onTap: () {},
            ),
            FilterChipButton(
              icon: Icons.category,
              label: 'Categories',
              active: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Accounts (2)')),
      isSemantics(
        label: 'Accounts (2)',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Categories')),
      isSemantics(label: 'Categories', isButton: true, isSelected: false),
    );
    semantics.dispose();
  });

  testWidgets('PIN: digits typed said in words, errors read out', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Widget pad({String? message}) => wrap(
      PinPad(
        title: 'Enter your PIN',
        message: message,
        isError: message != null,
        onCompleted: (_) async {},
      ),
    );
    await tester.pumpWidget(pad());
    expect(find.bySemanticsLabel(en.pinProgress(0, pinLength)), findsOne);

    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.pump();
    expect(find.bySemanticsLabel(en.pinProgress(2, pinLength)), findsOne);
    expect(
      tester.getSemantics(find.text('5')),
      isSemantics(label: '5', isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel(en.pinBackspace), findsOne);

    await tester.pumpWidget(pad(message: 'Wrong PIN'));
    expect(
      tester.getSemantics(find.text('Wrong PIN')),
      isSemantics(label: 'Wrong PIN', isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('swapping the accounts of a transfer is announced', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('a11y_swap'),
    ))!;
    final store = HiveDataStore();
    await tester.runAsync(() async {
      await store.init(path: dir.path);
      await store.openSession('u1');
      await seed(store);
    });
    addTearDown(
      () => tester.runAsync(() async {
        await Hive.close();
        await dir.delete(recursive: true);
      }),
    );

    final announced = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final map = message! as Map<Object?, Object?>;
        if (map['type'] == 'announce') {
          announced.add((map['data']! as Map)['message'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );

    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dataStoreProvider.overrideWithValue(store),
          sessionProvider.overrideWith(() => SessionController.fixed('u1')),
          authRepositoryProvider.overrideWithValue(amaniAuth()),
          exchangeRatesProvider.overrideWith(
            (ref, base) async => ExchangeRates(
              base: 'EUR',
              rates: {'EUR': 1, 'USD': 1.08},
              nextUpdateUnix: 4102444800,
            ),
          ),
        ],
        child: wrap(const NewTransferScreen()),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byTooltip(en.swapAccounts));
    await tester.pump();

    expect(announced, [en.accountsSwapped]);
  });
}
