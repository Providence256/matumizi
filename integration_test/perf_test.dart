// Frame timings of the main screens, on the demo data and on a heavy
// account. Needs a real build (profile mode), on a device or an emulator:
//
//   flutter drive --profile --driver=test_driver/perf_driver.dart \
//     --target=integration_test/perf_test.dart -d <device>
//
// Results: build/<scenario>.timeline_summary.json (see the driver).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:matumizi/src/app_bootstrap.dart';
import 'package:matumizi/src/app_bootstrap_fakes.dart';
import 'package:matumizi/src/common_widgets/ui_id.dart';
import 'package:matumizi/src/constants/ui_ids.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // One test: the app (and Hive) can only start once per run.
  testWidgets('demo data, then a heavy account', (tester) async {
    final container = await _launch(tester);
    await _scenarios(binding, tester, container, suffix: '');

    await _addTransactions(container, 3000);
    await _idle(tester, seconds: 3);
    await _scenarios(binding, tester, container, suffix: '_heavy');
  });
}

/// The app as in demo mode (real screens, Hive and services; no Firebase).
Future<ProviderContainer> _launch(WidgetTester tester) async {
  final bootstrap = AppBootstrap();
  await bootstrap.initCommon();
  final container = await bootstrap.createFakesProviderContainer();
  await tester.pumpWidget(bootstrap.createRootWidget(container: container));
  await bootstrap.startServices(container);
  // Demo data written, welcome splash gone.
  await _idle(tester, seconds: 4);
  return container;
}

Future<void> _scenarios(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  ProviderContainer container, {
  required String suffix,
}) async {
  final l10n = container.read(appLocalizationsProvider);

  await binding.traceAction(reportKey: 'tabs$suffix', () async {
    for (var round = 0; round < 2; round++) {
      for (final id in [
        UiIds.tabOverview,
        UiIds.tabWallet,
        UiIds.tabProfile,
        UiIds.tabHome,
      ]) {
        await tester.tap(_id(id));
        await _idle(tester);
      }
    }
  });

  await binding.traceAction(reportKey: 'home_scroll$suffix', () async {
    for (var i = 0; i < 3; i++) {
      await tester.fling(
        find.byType(Scrollable).first,
        const Offset(0, -600),
        2000,
      );
      await _idle(tester);
      await tester.fling(
        find.byType(Scrollable).first,
        const Offset(0, 600),
        2000,
      );
      await _idle(tester);
    }
  });

  await binding.traceAction(reportKey: 'transactions$suffix', () async {
    await tester.ensureVisible(find.text(l10n.seeAll));
    await tester.tap(find.text(l10n.seeAll));
    await _idle(tester);
    for (var i = 0; i < 3; i++) {
      await tester.fling(
        find.byType(Scrollable).last,
        const Offset(0, -800),
        3000,
      );
      await _idle(tester);
    }
    for (var i = 0; i < 3; i++) {
      await tester.fling(
        find.byType(Scrollable).last,
        const Offset(0, 800),
        3000,
      );
      await _idle(tester);
    }
    await tester.binding.handlePopRoute();
    await _idle(tester);
  });

  await binding.traceAction(reportKey: 'new_transaction$suffix', () async {
    for (var i = 0; i < 2; i++) {
      await tester.tap(_id(UiIds.newTransaction));
      await _idle(tester);
      await tester.binding.handlePopRoute();
      await _idle(tester);
    }
  });
}

Finder _id(String id) =>
    find.byWidgetPredicate((widget) => widget is UiId && widget.id == id);

/// Lets the app run in real time (pumpAndSettle would never end on the
/// screens with looping animations).
Future<void> _idle(WidgetTester tester, {int seconds = 1}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Copies of the demo transactions, spread over the last two years.
Future<void> _addTransactions(ProviderContainer container, int count) async {
  final repository = container.read(transactionRepositoryProvider);
  final models = repository.getAll();
  final now = DateTime.now();
  for (var i = 0; i < count; i++) {
    final model = models[i % models.length];
    await repository.saveTransaction(
      Transaction(
        id: 'perf-$i',
        comment: model.comment,
        categoryId: model.categoryId,
        type: model.type,
        date: now.subtract(Duration(hours: i * 6)),
        accountId: model.accountId,
        accountCurrency: model.accountCurrency,
        amountInAccountCurr: model.amountInAccountCurr,
      ),
    );
  }
}
