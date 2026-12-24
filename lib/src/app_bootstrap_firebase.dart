import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/exceptions/async_error_logger.dart';
import 'package:matumizi/src/exceptions/crash_handlers.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/exceptions/firebase_crash_reporter.dart';
import 'package:matumizi/src/routing/app_router.dart';
import 'package:matumizi/src/routing/screen_tracker.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:matumizi/src/features/analytics/data/firebase_performance_client.dart';
import 'package:matumizi/src/features/analytics/data/performance_client.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/application/analytics_user_properties.dart';
import 'package:matumizi/src/features/analytics/data/firebase_analytics_client.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:matumizi/src/features/sync/application/attachment_sync.dart';
import 'package:matumizi/src/features/sync/application/connection_status.dart';
import 'package:matumizi/src/features/sync/application/sync_failures.dart';
import 'package:matumizi/src/features/sync/presentation/sync_problem_notice.dart';
import 'package:matumizi/src/features/transaction/data/attachment_remote_repository.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:matumizi/firebase_options.dart';
import 'package:matumizi/src/app_bootstrap.dart';
import 'package:matumizi/src/app_check.dart';
import 'package:matumizi/src/features/authentication/application/account_deletion.dart';
import 'package:matumizi/src/features/authentication/application/account_watcher.dart';
import 'package:matumizi/src/features/authentication/presentation/signed_out_notice.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/default_categories.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/profile/data/profile_photo_repository.dart';
import 'package:matumizi/src/features/reminder/data/reminder_repository.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/sync/data/firestore_remote_store.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/utils/startup_timer.dart';
import 'package:matumizi/src/features/about/domain/app_links.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';
import 'package:matumizi/src/features/review/data/review_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// The production set-up: Firebase (sign-in, Firestore sync), Hive on the
/// phone, local notifications and the app lock.
extension AppBootstrapFirebase on AppBootstrap {
  Future<ProviderContainer> createFirebaseProviderContainer() async {
    await timeStartupStep(
      'Firebase',
      () => Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ),
    );

    // Start-up time until the first frame (`startup`), with each step's
    // duration. Sent only if the user allowed the statistics last time.
    final performance = FirebasePerformanceClient(FirebasePerformance.instance);
    final startupTrace = await performance.startTrace('startup');

    // Crashlytics, off in debug builds. Set up first: the steps below can
    // fail too.
    final crashReporter = FirebaseCrashReporter(FirebaseCrashlytics.instance);
    await timeStartupStep('Crashlytics', crashReporter.enable);
    // The one logger of the app.
    final errorLogger = ErrorLogger(crashReporter);
    installCrashHandlers(logger: errorLogger, reporter: crashReporter);
    // Before Auth and Firestore are used.
    await timeStartupStep('App Check', () => activateAppCheck(errorLogger));

    // Users' data encrypted, the key in the Keychain / Keystore.
    final dataStore = HiveDataStore(
      keys: FlutterSecureStore(),
      logger: errorLogger,
    );
    await timeStartupStep('Hive', dataStore.init);

    final notificationService = NotificationService(
      FlutterLocalNotificationsPlugin(),
    );
    await timeStartupStep('Notifications', notificationService.init);
    final attachmentRepository = await AttachmentRepository.create();
    // Receipt photos in Storage. A request gives up after 30 s instead of
    // 2 min: the sync tries again later anyway, and deleting an account
    // offline should fail quickly.
    final storage = FirebaseStorage.instance
      ..setMaxOperationRetryTime(const Duration(seconds: 30));
    // Sync failures: offline is only logged; a refusal by the server is
    // reported and the user told (see the listener below).
    final syncFailures = SyncFailures(logger: errorLogger);
    final attachmentSync = AttachmentSync(
      remote: FirebaseStorageAttachmentRepository(storage),
      files: attachmentRepository,
      dataStore: dataStore,
      failures: syncFailures,
    );
    final authRepository = AuthRepository(FirebaseAuth.instance);
    late final ProviderContainer container;
    Box<Reminder> reminders() =>
        dataStore.box<Reminder>(HiveDataStore.reminderBoxName);

    final userSync = UserSync(
      dataStore: dataStore,
      remoteFor: (uid) => FirestoreRemoteStore(FirebaseFirestore.instance, uid),
      // In the language chosen in the app.
      defaultCategories: () =>
          defaultCategories(container.read(appLocalizationsProvider)),
      onRemindersChanged: () => AppBootstrap.rescheduleReminders(container),
      onRecurringChanged: () => AppBootstrap.runRecurring(container),
      attachments: attachmentSync,
      failures: syncFailures,
      logger: errorLogger,
      performance: performance,
    );

    final session = SessionController(
      dataStore: dataStore,
      authChanges: authRepository.authStateChanges(),
      onOpen: (uid) async {
        await userSync.open(uid, existingUser: authRepository.isExistingUser);
        await ReminderRepository(reminders()).syncRemindersStates();
        // Asked once, before anything is scheduled, while the loading
        // screen shows (several schedulers asking at once would clash).
        await notificationService.requestPermission();
      },
      onClose: () async {
        await userSync.close();
        // The next user must not get the previous one's reminders.
        await notificationService.cancelAll();
        // Nor the previous one's PIN; also how "Forgot PIN?" gets out.
        await container.read(appLockProvider.notifier).disable();
      },
    );

    // Resolves once the session has closed after sign-out, so no screen is
    // still reading the boxes about to be erased.
    Future<void> untilSignedOut() async {
      if (container.read(sessionProvider) == null) return;
      final closed = Completer<void>();
      final subscription = container.listen<String?>(sessionProvider, (_, uid) {
        if (uid == null && !closed.isCompleted) closed.complete();
      });
      await closed.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {},
      );
      subscription.close();
    }

    // After the account is deleted (here or on the web): its boxes, receipt
    // photos and profile photo on this phone.
    Future<void> eraseLocalData(String uid) async {
      await untilSignedOut();
      final attachments = await dataStore.deleteUserData(uid);
      for (final path in attachments) {
        await attachmentRepository.delete(path);
      }
      final photoKey = ProfilePhotoRepository.keyFor(uid);
      final photo = dataStore.preferences.get(photoKey);
      if (photo != null) {
        await attachmentRepository.delete(photo);
        await dataStore.preferences.delete(photoKey);
      }
    }

    final accountDeletion = AccountDeletion(
      auth: authRepository,
      stopSync: userSync.close,
      restartSync: userSync.open,
      deleteCloudData: (uid) async {
        try {
          await userSync.deleteCloudData(uid);
        } on FirebaseException catch (e) {
          // Offline: nothing was deleted; say so in a way the user can act
          // on.
          // ('retry-limit-exceeded': Storage, for the receipt photos.)
          if (e.code == 'unavailable' || e.code == 'retry-limit-exceeded') {
            throw AuthException(AuthErrorCode.network);
          }
          rethrow;
        }
      },
      deleteLocalData: eraseLocalData,
    );

    container = ProviderContainer(
      observers: [AsyncErrorLogger(errorLogger)],
      overrides: [
        errorLoggerProvider.overrideWithValue(errorLogger),
        accountDeletionProvider.overrideWithValue(accountDeletion),
        dataStoreProvider.overrideWithValue(dataStore),
        sessionProvider.overrideWith(() => session),
        categoriesListProvider,
        notificationServiceProvider.overrideWithValue(notificationService),
        attachmentRepositoryProvider.overrideWithValue(attachmentRepository),
        attachmentSyncProvider.overrideWithValue(attachmentSync),
        // Usage statistics: Google Analytics only in the real app.
        analyticsClientProvider.overrideWithValue(
          FirebaseAnalyticsClient(FirebaseAnalytics.instance),
        ),
        performanceClientProvider.overrideWithValue(performance),
        // Store review requests: only in the real app.
        reviewServiceProvider.overrideWithValue(
          ReviewService(
            repository: ReviewRepository(
              inAppReview: InAppReview.instance,
              preferences: dataStore.preferences,
              appStoreId: AppLinks.appStoreId,
            ),
            transactionCount: () =>
                container.read(transactionRepositoryProvider).getAll().length,
            version: () async => (await PackageInfo.fromPlatform()).version,
          ),
        ),
        cloudReachabilityProvider.overrideWithValue(
          (uid) =>
              FirestoreRemoteStore(FirebaseFirestore.instance, uid).reachable(),
        ),
      ],
    );

    // Reports carry the account's uid (never its e-mail), to see whether a
    // crash hits one user or many.
    container.listen<String?>(
      sessionProvider,
      (_, uid) => crashReporter.setUserId(uid).ignore(),
      fireImmediately: true,
    );

    // Usage statistics: the user's choice (on by default), then the user
    // properties. Collection starts off until this runs.
    await container.read(analyticsServiceProvider).start();
    watchAnalyticsUserProperties(container);

    // Reports say which screen was open (and the ones before, in the logs);
    // the statistics count the screens viewed.
    final screens = ScreenTracker(
      crashReporter,
      onScreen: (screen) =>
          container.read(analyticsServiceProvider).screen(screen),
    );
    container.listen<GoRouter>(
      goRouterProvider,
      (_, router) => screens.attach(router),
      fireImmediately: true,
    );

    // Loaded before the first frame: a locked app never shows its content.
    await timeStartupStep(
      'App lock',
      container.read(appLockProvider.notifier).load,
    );

    // Notifications use the language chosen in the app, not the device's.
    notificationService.l10n = () => container.read(appLocalizationsProvider);
    notificationService.reminderBox = () =>
        dataStore.uid == null ? null : reminders();

    // In the language chosen in the app.
    syncFailures.problems.listen(
      (_) => showSyncProblemNotice(container.read(appLocalizationsProvider)),
    );

    // Signs out when the account is deleted or disabled outside the app.
    AccountWatcher(
      auth: authRepository,
      stopSync: userSync.close,
      deleteLocalData: eraseLocalData,
      onSignedOut: (reason) =>
          showSignedOutNotice(reason, container.read(appLocalizationsProvider)),
    ).start();

    await startupTrace.stop(metrics: startupMetrics());
    return container;
  }
}
