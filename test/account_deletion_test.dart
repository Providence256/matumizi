// Setting StateNotifier.state from outside the class is fine in tests.
// ignore_for_file: invalid_use_of_protected_member

import 'dart:io';
import 'dart:typed_data';

import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/authentication/application/account_deletion.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/settings/application/notification_settings_controller.dart';
import 'package:matumizi/src/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:toastification/toastification.dart';

import 'helpers/fake_remote_store.dart';

/// Records the steps; fails on demand.
class FakeAuth implements AuthRepository {
  FakeAuth(
    this.steps, {
    this.password = 'secret1',
    this.failDelete = false,
    this.google = false,
    this.googleCancels = false,
  });

  final List<String> steps;
  final String password;
  final bool failDelete;

  /// Signs in with Google: no password.
  final bool google;

  /// The user closes the Google sheet.
  final bool googleCancels;

  @override
  bool get hasPassword => !google;

  @override
  Future<bool> reauthenticateWithGoogle() async {
    steps.add('reauthGoogle');
    return !googleCancels;
  }

  @override
  AppUser? get currentUser => const AppUser(uid: 'alice', email: 'a@x.io');

  @override
  Future<void> reauthenticate(String password) async {
    steps.add('reauth');
    if (password != this.password) {
      throw AuthException(AuthErrorCode.invalidCredentials);
    }
  }

  @override
  Future<void> deleteCurrentUser() async {
    steps.add('deleteUser');
    if (failDelete) throw AuthException(AuthErrorCode.network);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AccountDeletion deletion(
  List<String> steps, {
  bool offline = false,
  bool failDelete = false,
  bool google = false,
  bool googleCancels = false,
}) => AccountDeletion(
  auth: FakeAuth(
    steps,
    failDelete: failDelete,
    google: google,
    googleCancels: googleCancels,
  ),
  stopSync: () async => steps.add('stopSync'),
  restartSync: (uid) async => steps.add('restartSync'),
  deleteCloudData: (uid) async {
    steps.add('cloud');
    if (offline) throw AuthException(AuthErrorCode.network);
  },
  deleteLocalData: (uid) async => steps.add('local $uid'),
);

void main() {
  group('AccountDeletion', () {
    test('deletes in the safe order', () async {
      final steps = <String>[];
      await deletion(steps).delete(password: 'secret1');
      expect(steps, [
        'reauth',
        'stopSync',
        'cloud',
        'deleteUser',
        'local alice',
      ]);
    });

    test('Google account: confirms with Google instead', () async {
      final steps = <String>[];
      await deletion(steps, google: true).delete();
      expect(steps, [
        'reauthGoogle',
        'stopSync',
        'cloud',
        'deleteUser',
        'local alice',
      ]);
    });

    test('Google sheet closed: nothing happens', () async {
      final steps = <String>[];
      await expectLater(
        deletion(steps, google: true, googleCancels: true).delete(),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthErrorCode.cancelled,
          ),
        ),
      );
      expect(steps, ['reauthGoogle']);
    });

    test('wrong password: nothing happens', () async {
      final steps = <String>[];
      await expectLater(
        deletion(steps).delete(password: 'nope'),
        throwsA(isA<AuthException>()),
      );
      expect(steps, ['reauth']);
    });

    test('offline: nothing is deleted and sync restarts', () async {
      final steps = <String>[];
      await expectLater(
        deletion(steps, offline: true).delete(password: 'secret1'),
        throwsA(isA<AuthException>()),
      );
      expect(steps, ['reauth', 'stopSync', 'cloud', 'restartSync']);
    });

    test('Firebase refuses: the data on the phone is kept', () async {
      final steps = <String>[];
      await expectLater(
        deletion(steps, failDelete: true).delete(password: 'secret1'),
        throwsA(isA<AuthException>()),
      );
      expect(steps, [
        'reauth',
        'stopSync',
        'cloud',
        'deleteUser',
        'restartSync',
      ]);
    });
  });

  group('erasing the data', () {
    late Directory dir;
    late HiveDataStore store;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('deletion_test');
      store = HiveDataStore();
      await store.init(path: dir.path);
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test("on the phone: only that user's boxes", () async {
      await store.openSession('bob');
      store.closeSession();
      await store.openSession('alice');
      await store
          .box<Transaction>(HiveDataStore.transactionBoxName)
          .add(
            Transaction(
              id: 't',
              categoryId: 'food',
              type: TransactionType.expense,
              date: DateTime(2026),
              accountId: 'main',
              accountCurrency: Currency(code: 'EUR', name: 'Euro'),
              amountInAccountCurr: 5,
              images: const ['attachments/receipt.jpg'],
            ),
          );

      final attachments = await store.deleteUserData('alice');

      expect(attachments, ['attachments/receipt.jpg']);
      expect(store.uid, isNull);
      expect(
        await Hive.boxExists(
          HiveDataStore.userBoxName(HiveDataStore.transactionBoxName, 'alice'),
        ),
        isFalse,
      );
      expect(
        await Hive.boxExists(
          HiveDataStore.userBoxName(HiveDataStore.transactionBoxName, 'bob'),
        ),
        isTrue,
      );
    });

    test('in the cloud: everything, tombstones included', () async {
      final server = FakeServer();
      server.collection('transactions')
        ..['t1'] = {'id': 't1'}
        ..['t2'] = null;
      server.collection('settings')['profile'] = {'didAddFirstAccount': true};
      final device = FakeDevice(server);
      final sync = UserSync(
        dataStore: store,
        remoteFor: (_) => device,
        defaultCategories: () => const [],
      );

      await sync.deleteCloudData('alice');
      expect(server.collection('transactions'), isEmpty);
      expect(server.collection('settings'), isEmpty);

      server.collection('budgets')['b'] = {'id': 'b'};
      device.goOffline();
      await expectLater(sync.deleteCloudData('alice'), throwsStateError);
      expect(server.collection('budgets'), isNotEmpty);
    });
  });

  group('DeleteAccountDialog', () {
    Future<List<String>> open(
      WidgetTester tester, {
      required List<String> steps,
      void Function(bool?)? onResult,
      bool google = false,
      bool googleCancels = false,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accountDeletionProvider.overrideWithValue(
              deletion(steps, google: google, googleCancels: googleCancels),
            ),
            authRepositoryProvider.overrideWithValue(
              FakeAuth(steps, google: google),
            ),
          ],
          child: ToastificationWrapper(
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => TextButton(
                  onPressed: () async {
                    final result = await showDialog<bool>(
                      context: context,
                      builder: (_) => const DeleteAccountDialog(),
                    );
                    onResult?.call(result);
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return steps;
    }

    testWidgets('explains, and requires the password', (tester) async {
      final steps = <String>[];
      await open(tester, steps: steps);

      expect(find.textContaining('cannot be undone'), findsOneWidget);
      await tester.tap(find.text('Delete forever'));
      await tester.pump();

      expect(find.text('Please enter your password'), findsOneWidget);
      expect(steps, isEmpty);
    });

    testWidgets('a wrong password is shown, nothing is deleted', (
      tester,
    ) async {
      final steps = <String>[];
      await open(tester, steps: steps);

      await tester.enterText(find.byType(TextField), 'nope');
      await tester.tap(find.text('Delete forever'));
      await tester.pumpAndSettle();

      expect(find.text('Incorrect email or password.'), findsOneWidget);
      expect(steps, ['reauth']);
    });

    testWidgets('Google account: no password, confirms with Google', (
      tester,
    ) async {
      final steps = <String>[];
      await open(tester, steps: steps, google: true);

      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('Google account'), findsOneWidget);
      await tester.tap(find.text('Confirm with Google'));
      await tester.pumpAndSettle();

      expect(steps.first, 'reauthGoogle');
      expect(steps.last, 'local alice');
      expect(find.byType(DeleteAccountDialog), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Google sheet closed: back to the dialog, no error', (
      tester,
    ) async {
      final steps = <String>[];
      await open(tester, steps: steps, google: true, googleCancels: true);

      await tester.tap(find.text('Confirm with Google'));
      await tester.pumpAndSettle();

      expect(steps, ['reauthGoogle']);
      expect(find.byType(DeleteAccountDialog), findsOneWidget);
      expect(
        find.text('Something went wrong. Please try again.'),
        findsNothing,
      );
    });

    testWidgets('deletes and closes', (tester) async {
      final steps = <String>[];
      bool? result;
      await open(tester, steps: steps, onResult: (r) => result = r);

      await tester.enterText(find.byType(TextField), 'secret1');
      await tester.tap(find.text('Delete forever'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(steps.last, 'local alice');
      expect(find.byType(DeleteAccountDialog), findsNothing);
      expect(find.text('Your account has been deleted'), findsOneWidget);
      // Lets the toast close.
      await tester.pump(const Duration(seconds: 5));
    });

    // Deleting the account signs out: the session closes while Settings
    // (which shows the per-user notification switches) is still on screen,
    // then the router replaces it by sign-in. Settings used to throw while
    // rebuilding signed out, which left the navigator broken: black screen.
    testWidgets('signing out under the Settings screen lands on sign-in', (
      tester,
    ) async {
      final flags = await tester.runAsync(
        () => Hive.openBox<bool>(
          HiveDataStore.userBoxName(HiveDataStore.flagBoxName, 'alice'),
          bytes: Uint8List(0),
        ),
      );
      addTearDown(() => tester.runAsync(flags!.close));
      final session = SessionController.fixed('alice');
      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(
            path: '/auth',
            builder: (_, _) => const Scaffold(body: Text('Sign in screen')),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, _) => Consumer(
              builder: (context, ref, _) {
                final alerts = ref.watch(notificationSettingsProvider);
                return Scaffold(
                  body: TextButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const DeleteAccountDialog(),
                    ),
                    child: Text('open ${alerts.budgetAlerts}'),
                  ),
                );
              },
            ),
          ),
        ],
      );
      final signingOut = AccountDeletion(
        auth: FakeAuth(<String>[]),
        stopSync: () async {},
        restartSync: (_) async {},
        deleteCloudData: (_) async {},
        // What Firebase sign-out does: the session closes, then the router
        // moves to sign-in.
        deleteLocalData: (_) async {
          session.state = null;
          await Future<void>.delayed(Duration.zero);
          router.go('/auth');
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accountDeletionProvider.overrideWithValue(signingOut),
            authRepositoryProvider.overrideWithValue(FakeAuth(<String>[])),
            sessionProvider.overrideWith(() => session),
          ],
          child: ToastificationWrapper(
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.tap(find.text('open true'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'secret1');
      await tester.tap(find.text('Delete forever'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Sign in screen'), findsOneWidget);
      expect(find.byType(DeleteAccountDialog), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  test('notification settings, read after sign-out, fall back to defaults', () {
    final container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(() => SessionController.fixed(null)),
      ],
    );
    addTearDown(container.dispose);

    final settings = container.read(notificationSettingsProvider);
    expect(settings.budgetAlerts, isTrue);
    expect(settings.weeklySummary, isTrue);
  });
}
