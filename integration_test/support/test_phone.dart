import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:matumizi/src/app_bootstrap.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/fake_auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/category/domain/default_categories.dart';
import 'package:matumizi/src/features/currency/data/exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/currency/data/fake_exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/lock/data/app_lock_repository.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/notifications/data/silent_notification_service.dart';
import 'package:matumizi/src/features/settings/data/app_preferences_repository.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

import '../../test/helpers/fake_remote_store.dart';

/// The texts the tests look for: the app runs in English.
final en = lookupAppLocalizations(const Locale('en'));

/// One phone running the real app (router, screens, Hive on disk), with
/// what is outside the phone faked: the sign-in ([FakeAuthRepository]), the
/// cloud (a [FakeServer] that several phones can share), the exchange rates,
/// notifications and the Keychain.
class TestPhone {
  TestPhone._(this.container, this.dataStore, this.folder);

  final ProviderContainer container;
  final HiveDataStore dataStore;
  final Directory folder;

  /// Starts the app on a new, empty phone. [signedIn]: already signed in
  /// (and set up by the test) or at the very first screen.
  static Future<TestPhone> start(
    WidgetTester tester, {
    required FakeServer cloud,
    bool signedIn = false,
  }) async {
    final folder = await Directory.systemTemp.createTemp('phone');
    final dataStore = HiveDataStore();
    await dataStore.init(path: folder.path);
    // English, whatever the simulator's language.
    await dataStore.preferences.put(AppPreferencesRepository.localeKey, 'en');

    final notifications = SilentNotificationService(
      FlutterLocalNotificationsPlugin(),
    );
    final auth = FakeAuthRepository(signedIn: signedIn);
    final userSync = UserSync(
      dataStore: dataStore,
      remoteFor: (_) => FakeDevice(cloud),
      defaultCategories: () => defaultCategories(en),
    );
    final session = SessionController(
      dataStore: dataStore,
      authChanges: auth.authStateChanges(),
      onOpen: (uid) => userSync.open(uid, existingUser: auth.isExistingUser),
      onClose: userSync.close,
    );

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        dataStoreProvider.overrideWithValue(dataStore),
        sessionProvider.overrideWith(() => session),
        notificationServiceProvider.overrideWithValue(notifications),
        attachmentRepositoryProvider.overrideWithValue(
          AttachmentRepository(Directory('${folder.path}/files')),
        ),
        appLockRepositoryProvider.overrideWithValue(
          AppLockRepository(InMemorySecureStore()),
        ),
        exchangeRateRemoteRepositoryProvider.overrideWithValue(
          FakeExchangeRateRemoteRepository(),
        ),
      ],
    );
    await container.read(appLockProvider.notifier).load();

    await tester.pumpWidget(
      AppBootstrap().createRootWidget(container: container),
    );
    final phone = TestPhone._(container, dataStore, folder);
    // Even when the test fails: the next test must not find this phone's
    // boxes still open.
    addTearDown(() => phone.close(tester));
    // The welcome splash, then the first screen.
    await settle(tester, const Duration(seconds: 5));
    return phone;
  }

  bool _closed = false;

  List<Transaction> get transactions => dataStore
      .box<Transaction>(HiveDataStore.transactionBoxName)
      .values
      .toList();

  List<Budget> get budgets =>
      dataStore.box<Budget>(HiveDataStore.budgetBoxName).values.toList();

  Account account(String name) => dataStore
      .box<Account>(HiveDataStore.accountBoxName)
      .values
      .singleWhere((a) => a.name == name);

  /// A second account, made directly (its screen isn't what is tested).
  Future<void> addAccount(String name, {required double balance}) async {
    await dataStore.createAccount(
      Account(
        id: 'account-$name',
        name: name,
        currency: dataStore.getDefaultCurrency(),
        balance: balance,
        iconName: AppAssets.moneyBag,
        iconColor: Colors.teal,
      ),
    );
  }

  /// The phone is put away: the next one starts from nothing.
  Future<void> close(WidgetTester tester) async {
    if (_closed) return;
    _closed = true;
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await Hive.close();
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}

/// Lets the app work for [time] (real time: disk, sync, animations).
Future<void> settle(
  WidgetTester tester, [
  Duration time = const Duration(milliseconds: 800),
]) async {
  final end = DateTime.now().add(time);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Waits until [finder] shows (at most [timeout]).
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
  bool absent = false,
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty != absent) {
    if (DateTime.now().isAfter(end)) {
      fail(
        '${absent ? 'Still shown' : 'Not shown'} after '
        '${timeout.inSeconds} s: $finder\n'
        'On screen: ${visibleTexts().join(' | ')}',
      );
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Taps the widget showing [text] (scrolled into view first), then lets
/// the app react.
Future<void> tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

/// Taps the button labelled [text] (not a title with the same words).
Future<void> tapButton(WidgetTester tester, String text) => _tap(
  tester,
  find.ancestor(
    of: find.text(text),
    // Elevated, filled, text and outlined buttons alike.
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  ),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await waitFor(tester, finder);
  // The keyboard may hide it: closed, then the widget scrolled into view.
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(tester, const Duration(milliseconds: 400));
  await tester.ensureVisible(finder.first);
  // Until it can be touched: a sheet may still be sliding up.
  await waitFor(tester, finder.hitTestable());
  await tester.tap(finder.hitTestable().first);
  await settle(tester);
}

/// Types [text] in the field whose hint or label is [hint].
Future<void> fill(WidgetTester tester, String hint, String text) async {
  final field = find.widgetWithText(TextField, hint);
  await waitFor(tester, field);
  await tester.enterText(field.first, text);
  await settle(tester, const Duration(milliseconds: 300));
}

/// The texts on screen, to see where a test stopped.
List<String> visibleTexts() => [
  for (final element in find.byType(Text).hitTestable().evaluate())
    if ((element.widget as Text).data case final String data) data,
];

/// The user leaves the app (home button) and comes back to it.
Future<void> leaveAndComeBack(WidgetTester tester) async {
  final binding = tester.binding;
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    binding.handleAppLifecycleStateChanged(state);
  }
  // No waiting here: in the background the app draws no frames, and a pump
  // would wait for one forever.
  for (final state in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    binding.handleAppLifecycleStateChanged(state);
  }
  await settle(tester);
}
