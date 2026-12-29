import 'package:matumizi/src/features/lock/data/app_lock_repository.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/home_widget/application/home_widget_updater.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/features/overview/domain/month_summary.dart';
import 'package:matumizi/src/features/overview/application/reports_service.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'helpers/l10n.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

class FakeDataStore extends HiveDataStore {
  @override
  Currency getDefaultCurrency() => eur;
}

class MemoryStore implements SecureStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  setUp(() => Intl.defaultLocale = 'fr');
  tearDown(() => Intl.defaultLocale = null);

  ProviderContainer container({String? uid = 'u1'}) {
    final c = ProviderContainer(
      overrides: [
        appLocalizationsProvider.overrideWithValue(fr),
        sessionProvider.overrideWith(() => SessionController.fixed(uid)),
        dataStoreProvider.overrideWithValue(FakeDataStore()),
        totalBalanceProvider.overrideWithValue(1234.5),
        currentMonthSummaryProvider.overrideWithValue(
          AsyncData(
            MonthSummary.compute(
              transactions: const [],
              month: DateTime(2026, 10),
              toDefaultCurrency: (_) => 0,
            ),
          ),
        ),
        appLockRepositoryProvider.overrideWithValue(
          AppLockRepository(MemoryStore()),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('shows the balance and the month, in French', () {
    final content = container().read(homeWidgetContentProvider);
    expect(content.label, fr.totalBalance);
    expect(content.balance, contains('234,50'));
    expect(content.month, fr.widgetMonthExpenses('0,00 €'));
  });

  test('signed out: no amounts', () {
    final content = container(uid: null).read(homeWidgetContentProvider);
    expect(content.balance, '—');
    expect(content.month, fr.widgetSignedOut);
  });

  test('app lock on: amounts hidden on the home screen', () async {
    final c = container();
    await c.read(appLockProvider.notifier).setPin('2468');
    final content = c.read(homeWidgetContentProvider);
    expect(content.balance, isNot(contains('1')));
    expect(content.month, fr.widgetHidden);
  });

  test('sends once per change, after a pause', () {
    fakeAsync((async) {
      final sent = <HomeWidgetContent>[];
      final updater = HomeWidgetUpdater(send: (c) async => sent.add(c));
      HomeWidgetContent content(String balance) =>
          HomeWidgetContent(label: 'l', balance: balance, month: 'm', add: 'a');

      // A burst of changes (a sync): only the last one is sent.
      updater
        ..update(content('1'))
        ..update(content('2'))
        ..update(content('3'));
      async.elapse(const Duration(seconds: 2));
      expect(sent.map((c) => c.balance), ['3']);

      // Same content again: nothing to send.
      updater.update(content('3'));
      async.elapse(const Duration(seconds: 2));
      expect(sent, hasLength(1));
    });
  });

  test('only the widget "+" link opens Add transaction', () {
    expect(isWidgetAddLink(Uri.parse('expensetracker://add')), isTrue);
    expect(isWidgetAddLink(Uri.parse('expensetracker://open')), isFalse);
    // iOS: the widget adds `homeWidget` for home_widget.
    expect(
      isWidgetAddLink(Uri.parse('expensetracker://add?homeWidget')),
      isTrue,
    );
    expect(
      isWidgetAddLink(Uri.parse('expensetracker://open?homeWidget')),
      isFalse,
    );
    expect(isWidgetAddLink(null), isFalse);
  });
}
