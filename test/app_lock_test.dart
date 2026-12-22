import 'package:matumizi/src/features/lock/data/app_lock_repository.dart';
import 'package:matumizi/src/features/lock/domain/app_lock_state.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/lock/data/biometric_auth.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/features/lock/domain/pin.dart';
import 'package:matumizi/src/features/lock/presentation/app_lock_gate.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/l10n.dart';

class MemoryStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class FakeBiometrics extends BiometricAuth {
  FakeBiometrics() : super(null);

  bool succeeds = true;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return succeeds;
  }
}

void main() {
  test('the PIN is stored hashed and salted', () {
    final salt = newSalt();
    expect(hashPin('1234', salt), hashPin('1234', salt));
    expect(hashPin('1234', salt), isNot(hashPin('1235', salt)));
    expect(hashPin('1234', salt), isNot(hashPin('1234', newSalt())));
    expect(hashPin('1234', salt), isNot(contains('1234')));
  });

  test('waiting time grows with the mistakes', () {
    expect(lockoutFor(4), isNull);
    expect(lockoutFor(5), const Duration(seconds: 30));
    expect(lockoutFor(6), const Duration(minutes: 1));
    expect(lockoutFor(7), const Duration(minutes: 2));
    expect(lockoutFor(50), const Duration(minutes: 15));
  });

  group('AppLockController', () {
    late MemoryStore store;
    late FakeBiometrics biometrics;
    late DateTime now;

    /// A new container each time: like an app restart, it reads the store
    /// again.
    AppLockController controller() {
      final container = ProviderContainer(
        overrides: [
          appLockRepositoryProvider.overrideWithValue(AppLockRepository(store)),
          biometricAuthProvider.overrideWithValue(biometrics),
          appLockProvider.overrideWith(
            () => AppLockController(clock: () => now),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container.read(appLockProvider.notifier);
    }

    setUp(() {
      store = MemoryStore();
      biometrics = FakeBiometrics();
      now = DateTime(2026, 10, 21, 12);
    });

    test('off by default; once on, the app starts locked', () async {
      final first = controller();
      await first.load();
      expect(first.state.enabled, isFalse);
      expect(first.state.locked, isFalse);

      await first.setPin('2468');
      expect(first.state.enabled, isTrue);
      expect(store.values.values, isNot(contains('2468')));

      final restarted = controller();
      await restarted.load();
      expect(restarted.state.locked, isTrue);
      expect(await restarted.unlockWithPin('1111'), PinCheck.wrong);
      expect(restarted.state.locked, isTrue);
      expect(await restarted.unlockWithPin('2468'), PinCheck.correct);
      expect(restarted.state.locked, isFalse);
    });

    test('too many wrong PINs: wait, even after a restart', () async {
      final lock = controller();
      await lock.load();
      await lock.setPin('2468');

      for (var i = 0; i < 5; i++) {
        expect(await lock.unlockWithPin('0000'), PinCheck.wrong);
      }
      // Even the right PIN is refused for now.
      expect(await lock.unlockWithPin('2468'), PinCheck.throttled);

      // Killing the app does not reset the counter.
      final restarted = controller();
      await restarted.load();
      expect(restarted.state.failedAttempts, 5);
      expect(await restarted.unlockWithPin('2468'), PinCheck.throttled);

      now = now.add(const Duration(seconds: 31));
      expect(await restarted.unlockWithPin('2468'), PinCheck.correct);
      expect(restarted.state.failedAttempts, 0);
      expect(restarted.state.lockedUntil, isNull);
    });

    test('locks again after the chosen delay away', () async {
      final lock = controller();
      await lock.load();
      await lock.setPin('2468');
      expect(lock.state.delay, LockDelay.oneMinute);

      // A quick look at a message: still open.
      lock.onLeave();
      now = now.add(const Duration(seconds: 20));
      lock.onReturn();
      expect(lock.state.locked, isFalse);

      lock.onLeave();
      now = now.add(const Duration(minutes: 2));
      lock.onReturn();
      expect(lock.state.locked, isTrue);

      await lock.unlockWithPin('2468');
      await lock.setDelay(LockDelay.immediately);
      lock.onLeave();
      lock.onReturn();
      expect(lock.state.locked, isTrue);
    });

    test('fingerprint unlocks only when turned on and recognised', () async {
      final lock = controller();
      await lock.load();
      await lock.setPin('2468');
      lock.onLeave();
      now = now.add(const Duration(minutes: 5));
      lock.onReturn();

      expect(await lock.unlockWithBiometrics('why'), isFalse);
      expect(biometrics.prompts, 0);

      await lock.setBiometrics(true);
      biometrics.succeeds = false;
      expect(await lock.unlockWithBiometrics('why'), isFalse);
      expect(lock.state.locked, isTrue);

      biometrics.succeeds = true;
      expect(await lock.unlockWithBiometrics('why'), isTrue);
      expect(lock.state.locked, isFalse);
    });

    test('turning it off forgets everything', () async {
      final lock = controller();
      await lock.load();
      await lock.setPin('2468');
      await lock.setBiometrics(true);
      await lock.disable();

      expect(store.values, isEmpty);
      final restarted = controller();
      await restarted.load();
      expect(restarted.state.enabled, isFalse);
      expect(restarted.state.locked, isFalse);
    });
  });

  group('AppLockGate', () {
    late MemoryStore store;

    setUp(() async {
      store = MemoryStore();
      await AppLockRepository(store).savePin('2468');
    });

    /// The app restarted with the PIN on: locked, loaded before the first
    /// frame as at start-up.
    Future<ProviderContainer> restarted({String? uid = 'u1'}) async {
      final container = ProviderContainer(
        overrides: [
          appLockRepositoryProvider.overrideWithValue(AppLockRepository(store)),
          biometricAuthProvider.overrideWithValue(FakeBiometrics()),
          sessionProvider.overrideWith(() => SessionController.fixed(uid)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(appLockProvider.notifier).load();
      return container;
    }

    Future<Widget> app({String? uid = 'u1'}) async => UncontrolledProviderScope(
      container: await restarted(uid: uid),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppLockGate(child: child!),
        home: const Scaffold(body: Text('My balance')),
      ),
    );

    Future<void> type(WidgetTester tester, String pin) async {
      for (final digit in pin.split('')) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    testWidgets('the PIN opens the app; a wrong one is refused', (
      tester,
    ) async {
      await tester.pumpWidget(await app());
      await tester.pump();

      expect(find.text(en.enterPin), findsOneWidget);

      await type(tester, '1357');
      expect(find.text(en.wrongPin), findsOneWidget);
      expect(find.text(en.enterPin), findsOneWidget);

      await type(tester, '2468');
      expect(find.text(en.enterPin), findsNothing);
      expect(find.text('My balance'), findsOneWidget);
    });

    testWidgets('no lock screen while signed out', (tester) async {
      await tester.pumpWidget(await app(uid: null));
      await tester.pump();
      expect(find.text(en.enterPin), findsNothing);
    });

    testWidgets('French, small phone: the lock screen fits', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: await restarted(),
          child: MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => AppLockGate(child: child!),
            home: const Scaffold(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text(fr.enterPin), findsOneWidget);
      expect(find.text(fr.forgotPin), findsOneWidget);
    });
  });
}
