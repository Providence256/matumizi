import 'dart:async';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:matumizi/src/app_bootstrap.dart';
import 'package:matumizi/src/exceptions/async_error_logger.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/authentication/application/account_deletion.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/fake_auth_repository.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/currency/data/exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/currency/data/fake_exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/demo/data/demo_seed.dart';
import 'package:matumizi/src/features/lock/application/app_lock_controller.dart';
import 'package:matumizi/src/features/lock/data/app_lock_repository.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/features/notifications/data/notification_service.dart';
import 'package:matumizi/src/features/notifications/data/silent_notification_service.dart';
import 'package:matumizi/src/features/reminder/data/reminder_repository.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:path_provider/path_provider.dart';

/// The demo mode (`--dart-define=DEMO=true`): the app with realistic data
/// and nothing real behind it, for the store captures (plan, phase 9).
///
/// - No Firebase at all: a user already signed in ([FakeAuthRepository])
///   and no sync, so the demo data never reaches the real cloud.
/// - Its own folder, emptied at each start, so the user's real data is
///   never touched and every start shows the same data.
/// - Fixed exchange rates, no network.
/// - No PIN or key in the real Keychain / Keystore.
/// - Notifications: never asks for the permission and schedules nothing
///   ([SilentNotificationService]).
///
/// Changing the language in the app rebuilds the data in that language
/// (account names, notes, categories).
extension AppBootstrapFakes on AppBootstrap {
  Future<ProviderContainer> createFakesProviderContainer() async {
    const errorLogger = ErrorLogger();

    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory('${documents.path}/demo');
    if (folder.existsSync()) await folder.delete(recursive: true);
    await folder.create(recursive: true);

    final dataStore = HiveDataStore(logger: errorLogger);
    await dataStore.init(path: folder.path);

    final notificationService = SilentNotificationService(
      FlutterLocalNotificationsPlugin(),
    );
    await notificationService.init();
    // Left by an earlier run, real or demo.
    await notificationService.cancelAll();

    // Its own attachments folder inside the demo one.
    final attachments = AttachmentRepository(folder);
    final auth = FakeAuthRepository();
    late final ProviderContainer container;
    Box<Reminder> reminders() =>
        dataStore.box<Reminder>(HiveDataStore.reminderBoxName);
    AppLocalizations l10n() => container.read(appLocalizationsProvider);

    final session = SessionController(
      dataStore: dataStore,
      authChanges: auth.authStateChanges(),
      onOpen: (uid) async {
        await DemoSeed(dataStore, l10n()).reset();
        await ReminderRepository(reminders()).syncRemindersStates();
      },
    );

    container = ProviderContainer(
      observers: [const AsyncErrorLogger(errorLogger)],
      overrides: [
        errorLoggerProvider.overrideWithValue(errorLogger),
        authRepositoryProvider.overrideWithValue(auth),
        dataStoreProvider.overrideWithValue(dataStore),
        sessionProvider.overrideWith(() => session),
        notificationServiceProvider.overrideWithValue(notificationService),
        attachmentRepositoryProvider.overrideWithValue(attachments),
        appLockRepositoryProvider.overrideWithValue(
          AppLockRepository(InMemorySecureStore()),
        ),
        exchangeRateRemoteRepositoryProvider.overrideWithValue(
          FakeExchangeRateRemoteRepository(),
        ),
        accountDeletionProvider.overrideWithValue(
          AccountDeletion(
            auth: auth,
            stopSync: () async {},
            restartSync: (_) async {},
            deleteCloudData: (_) async {},
            deleteLocalData: (uid) async {
              await dataStore.deleteUserData(uid);
            },
          ),
        ),
      ],
    );

    await container.read(appLockProvider.notifier).load();
    notificationService.l10n = l10n;
    notificationService.reminderBox = () =>
        dataStore.uid == null ? null : reminders();

    // The data in the language now chosen in the app.
    container.listen<AppLocalizations>(appLocalizationsProvider, (
      previous,
      next,
    ) {
      if (previous?.localeName == next.localeName) return;
      if (dataStore.uid == null) return;
      unawaited(DemoSeed(dataStore, next).reset());
    });

    return container;
  }
}
