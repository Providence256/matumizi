import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/core/storage/attachment_storage.dart';
import 'package:expense_tracker/core/sync/firestore_remote_store.dart';
import 'package:expense_tracker/core/sync/user_sync.dart';
import 'package:expense_tracker/features/authentication/application/account_deletion.dart';
import 'package:expense_tracker/features/authentication/data/auth_repository.dart';
import 'package:expense_tracker/features/budget/application/weekly_summary_scheduler.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/default_categories.dart';
import 'package:expense_tracker/features/home_widget/home_widget_updater.dart';
import 'package:expense_tracker/features/lock/application/app_lock_controller.dart';
import 'package:expense_tracker/features/lock/data/biometric_auth.dart';
import 'package:expense_tracker/features/lock/data/secure_store.dart';
import 'package:expense_tracker/features/lock/presentation/app_lock_gate.dart';
import 'package:expense_tracker/features/profile/data/profile_photo.dart';
import 'package:expense_tracker/features/recurring/application/recurring_engine.dart';
import 'package:expense_tracker/features/reminder/application/daily_tracking_scheduler.dart';
import 'package:expense_tracker/features/reminder/data/reminder_repository.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/settings/data/app_preferences.dart';
import 'package:expense_tracker/features/subscriptions/application/payment_reminder_scheduler.dart';
import 'package:expense_tracker/firebase_options.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/persistence/session.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/notification_service.dart';
import 'package:expense_tracker/themes/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AppAssets.preloadSVGs();
  // Date names for every supported language (English, French).
  await initializeDateFormatting();

  final dataStore = HiveDataStore();
  await dataStore.init();

  final plugin = FlutterLocalNotificationsPlugin();
  final notificationService = NotificationService(plugin);
  await notificationService.init();
  final attachmentStorage = await AttachmentStorage.create();
  // Loaded before the first frame: a locked app never shows its content.
  final appLock = AppLockController(FlutterSecureStore(), BiometricAuth());
  await appLock.load();

  late final ProviderContainer container;
  // Creates the occurrences of recurring series that have fallen due.
  Future<void> runRecurring() async {
    await container.read(recurringEngineProvider)?.run();
  }

  Box<Reminder> reminders() =>
      dataStore.box<Reminder>(HiveDataStore.reminderBoxName);
  Future<void> rescheduleReminders() =>
      notificationService.rescheduleAll(reminders().values);

  final userSync = UserSync(
    dataStore: dataStore,
    remoteFor: (uid) => FirestoreRemoteStore(FirebaseFirestore.instance, uid),
    // In the language chosen in the app.
    defaultCategories: () =>
        defaultCategories(container.read(appLocalizationsProvider)),
    onRemindersChanged: rescheduleReminders,
    onRecurringChanged: () async => runRecurring(),
  );

  final session = SessionController(
    dataStore: dataStore,
    authChanges: AuthRepository(FirebaseAuth.instance).authStateChanges(),
    onOpen: (uid) async {
      await userSync.open(
        uid,
        existingUser: AuthRepository(FirebaseAuth.instance).isExistingUser,
      );
      await ReminderRepository(reminders()).syncRemindersStates();
      // Asked once, before anything is scheduled, while the loading screen
      // shows (several schedulers asking at once would clash).
      await notificationService.requestPermission();
    },
    onClose: () async {
      await userSync.close();
      // The next user must not get the previous one's reminders.
      await notificationService.cancelAll();
      // Nor the previous one's PIN; also how "Forgot PIN?" gets out.
      await appLock.disable();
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
    await closed.future.timeout(const Duration(seconds: 10), onTimeout: () {});
    subscription.close();
  }

  final accountDeletion = AccountDeletion(
    auth: AuthRepository(FirebaseAuth.instance),
    stopSync: userSync.close,
    restartSync: userSync.open,
    deleteCloudData: (uid) async {
      try {
        await userSync.deleteCloudData(uid);
      } on FirebaseException catch (e) {
        // Offline: nothing was deleted; say so in a way the user can act on.
        if (e.code == 'unavailable') {
          throw AuthException(AuthErrorCode.network);
        }
        rethrow;
      }
    },
    deleteLocalData: (uid) async {
      await untilSignedOut();
      final attachments = await dataStore.deleteUserData(uid);
      for (final path in attachments) {
        await attachmentStorage.delete(path);
      }
      final photoKey = ProfilePhotoController.keyFor(uid);
      final photo = dataStore.preferences.get(photoKey);
      if (photo != null) {
        await attachmentStorage.delete(photo);
        await dataStore.preferences.delete(photoKey);
      }
    },
  );

  container = ProviderContainer(
    overrides: [
      accountDeletionProvider.overrideWithValue(accountDeletion),
      dataStoreProvider.overrideWithValue(dataStore),
      sessionProvider.overrideWith((ref) => session),
      categoriesListProvider,
      notificationServiceProvider.overrideWithValue(notificationService),
      attachmentStorageProvider.overrideWithValue(attachmentStorage),
      appLockProvider.overrideWith((ref) => appLock),
    ],
  );

  // Notifications use the language chosen in the app, not the device's.
  notificationService.l10n = () => container.read(appLocalizationsProvider);
  notificationService.reminderBox = () =>
      dataStore.uid == null ? null : reminders();

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));

  // Tapping the daily tracking reminder opens "Add transaction" — once the
  // user's data is open (the app may have just been launched by the tap).
  // "+" on the home screen widget: same path as a notification tap.
  const widgetAddPayload = 'widget-add';
  String? pendingPayload = await notificationService.launchPayload();
  try {
    if (isWidgetAddLink(await widgetLaunchLink())) {
      pendingPayload ??= widgetAddPayload;
    }
  } catch (e) {
    debugPrint('Home widget launch check failed: $e');
  }
  void openPending() {
    final payload = pendingPayload;
    if (payload == null || container.read(sessionProvider) == null) return;
    pendingPayload = null;
    final route = switch (payload) {
      NotificationService.dailyTrackingPayload ||
      widgetAddPayload => AppRoute.transaction,
      NotificationService.subscriptionReminderPayload => AppRoute.subscriptions,
      NotificationService.debtReminderPayload => AppRoute.debts,
      _ => null,
    };
    if (route == null) return;

    // Pushed while the loading screen shows, the screen would be replaced
    // by the redirect to Home that follows: wait until the app is shown.
    final router = container.read(goRouterProvider);
    bool onApp() => !const {
      '/',
      '/loading',
      '/auth',
      '/default-currency',
      '/default-account',
    }.contains(router.routerDelegate.currentConfiguration.uri.path);
    if (onApp()) {
      router.pushNamed(route.name);
      return;
    }
    late final VoidCallback whenOnApp;
    whenOnApp = () {
      if (!onApp()) return;
      router.routerDelegate.removeListener(whenOnApp);
      router.pushNamed(route.name);
    };
    router.routerDelegate.addListener(whenOnApp);
  }

  notificationService.onOpen = (payload) {
    pendingPayload = payload;
    openPending();
  };
  HomeWidget.widgetClicked.listen((uri) {
    if (!isWidgetAddLink(uri)) return;
    pendingPayload = widgetAddPayload;
    openPending();
  });

  // Keeps the home screen widget in step with the balance, the month's
  // spending, the language, sign-in and the app lock.
  final widgetUpdater = HomeWidgetUpdater();
  container.listen<HomeWidgetContent>(
    homeWidgetContentProvider,
    (_, content) => widgetUpdater.update(content),
    fireImmediately: true,
  );

  container.listen<String?>(sessionProvider, (_, uid) {
    if (uid == null) return;
    // Not inside this notification: the providers built on the session
    // (repositories) only see the new user once it has been delivered.
    // Reading them here gave the signed-out state and threw.
    Future(() {
      if (container.read(sessionProvider) != uid) return;
      unawaited(rescheduleReminders());
      unawaited(runRecurring());
      openPending();
    });
  }, fireImmediately: true);

  // Coming back to the app (e.g. the next morning): today's rent is due.
  AppLifecycleListener(onResume: () => unawaited(runRecurring()));

  // Kept alive for the whole run; they rebuild for each signed-in user.
  container.listen(weeklySummarySchedulerProvider, (_, _) {});
  container.listen(dailyTrackingSchedulerProvider, (_, _) {});
  container.listen(paymentReminderSchedulerProvider, (_, _) {});
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The phone's language changed while the app was open: with "system
  /// language", amounts and dates must follow, not only the texts.
  @override
  void didChangeLocales(List<Locale>? locales) {
    ref.invalidate(appLocaleProvider);
  }

  /// Text stops growing past this: beyond it, screens built for phones can
  /// no longer hold French labels.
  static const _maxTextScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final goRouter = ref.watch(goRouterProvider);
    final preferences = ref.watch(appPreferencesProvider);
    // DateFormat and NumberFormat (MoneyFormat) read this default.
    Intl.defaultLocale = ref.watch(appLocaleProvider).languageCode;

    return ToastificationWrapper(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => context.l10n.appTitle,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: preferences.themeMode,
        locale: preferences.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: goRouter,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxTextScale,
          child: AppLockGate(child: child!),
        ),
      ),
    );
  }
}
