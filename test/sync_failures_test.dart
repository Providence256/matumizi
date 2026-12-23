import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/sync/application/sync_failures.dart';
import 'package:matumizi/src/features/sync/application/sync_service.dart';
import 'package:matumizi/src/features/sync/data/remote_store.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/features/sync/data/sync_errors.dart';

import 'crash_reporting_test.dart' show FakeCrashReporter;

FirebaseException firestore(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

/// A server that refuses every write (rules, App Check...).
class RefusingStore implements RemoteStore {
  @override
  Stream<RemoteSnapshot> watch(String collection) =>
      Stream.value(const RemoteSnapshot([], fromServer: true));

  @override
  Future<void> put(String collection, String id, Map<String, Object?> data) =>
      Future.error(firestore('permission-denied'));

  @override
  Future<void> remove(String collection, String id) =>
      Future.error(firestore('permission-denied'));

  @override
  Future<void> deleteAll(List<String> collections) async {}
}

void main() {
  group('isTransientSyncError', () {
    test('no network, a slow or busy server: transient', () {
      expect(isTransientSyncError(const SocketException('x')), isTrue);
      expect(isTransientSyncError(TimeoutException('x')), isTrue);
      expect(isTransientSyncError(firestore('unavailable')), isTrue);
      expect(isTransientSyncError(firestore('deadline-exceeded')), isTrue);
      expect(
        isTransientSyncError(
          FirebaseException(plugin: 'firebase_storage', code: 'unknown'),
        ),
        isTrue,
      );
    });

    test('refused by the server, or a bug: not transient', () {
      expect(isTransientSyncError(firestore('permission-denied')), isFalse);
      expect(isTransientSyncError(firestore('resource-exhausted')), isFalse);
      expect(isTransientSyncError(firestore('unknown')), isFalse);
      expect(
        isTransientSyncError(
          FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
        ),
        isFalse,
      );
      expect(isTransientSyncError(StateError('bug')), isFalse);
    });
  });

  group('SyncFailures', () {
    late FakeCrashReporter reporter;
    late DateTime now;
    late SyncFailures failures;
    late List<void> told;

    setUp(() {
      reporter = FakeCrashReporter();
      now = DateTime(2026, 12, 23, 10);
      failures = SyncFailures(logger: ErrorLogger(reporter), now: () => now);
      told = [];
      failures.problems.listen(told.add);
    });

    test('offline: logged only, the user is not bothered', () async {
      failures.report(
        firestore('unavailable'),
        StackTrace.current,
        where: 'Sync accounts',
      );
      await pumpEventQueue();

      expect(told, isEmpty);
      expect(reporter.errors, isEmpty);
    });

    test('refused: reported to Crashlytics and the user is told', () async {
      failures.report(
        firestore('permission-denied'),
        StackTrace.current,
        where: 'Sync accounts',
      );
      await pumpEventQueue();

      expect(told, hasLength(1));
      expect(reporter.errors.single.reason, 'Sync accounts');
    });

    test(
      'told at most once per quiet period, every failure reported',
      () async {
        void refuse() => failures.report(
          firestore('permission-denied'),
          StackTrace.current,
          where: 'Sync transactions',
        );
        refuse();
        now = now.add(const Duration(minutes: 1));
        refuse();
        now = now.add(const Duration(minutes: 5));
        refuse();
        await pumpEventQueue();

        expect(told, hasLength(2));
        expect(reporter.errors, hasLength(3));
      },
    );
  });

  test('a write the server refuses reaches SyncFailures', () async {
    final dir = await Directory.systemTemp.createTemp('sync_failures_test');
    Hive.init(dir.path);
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    final box = await Hive.openBox<String>('notes');
    final failures = SyncFailures(now: () => DateTime(2026));
    final told = <void>[];
    failures.problems.listen(told.add);

    final sync = SyncService(
      remote: RefusingStore(),
      collections: [
        SyncCollection(
          'notes',
          box,
          SyncCodec<String>(
            idOf: (note) => note,
            encode: (note) => {'id': note},
            decode: (json) => json['id'] as String,
          ),
        ),
      ],
      failures: failures,
    )..start();
    addTearDown(sync.dispose);

    await box.add('hello');
    await pumpEventQueue();

    expect(told, hasLength(1));
  });
}
