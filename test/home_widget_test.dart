import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/home_widget/home_widget_updater.dart';
import 'package:expense_tracker/features/lock/application/app_lock_controller.dart';
import 'package:expense_tracker/features/lock/data/biometric_auth.dart';
import 'package:expense_tracker/features/lock/data/secure_store.dart';
import 'package:expense_tracker/features/overview/domain/month_summary.dart';
import 'package:expense_tracker/features/overview/presentation/overview_providers.dart';
import 'package:expense_tracker/features/settings/data/app_preferences.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/persistence/session.dart';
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

  ProviderContainer container({String? uid = 'u1', AppLockController? lock}) {
    final c = ProviderContainer(
      overrides: [
        appLocalizationsProvider.overrideWithValue(fr),
        sessionProvider.overrideWith((ref) => SessionController.fixed(uid)),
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
        if (lock != null) appLockProvider.overrideWith((ref) => lock),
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
    final lock = AppLockController(MemoryStore(), BiometricAuth());
    await lock.setPin('2468');
    final content = container(lock: lock).read(homeWidgetContentProvider);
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
    expect(isWidgetAddLink(null), isFalse);
  });
}
