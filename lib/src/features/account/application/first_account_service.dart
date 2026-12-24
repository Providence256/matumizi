import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// The last setup step: the user's first account.
class FirstAccountService {
  FirstAccountService({
    required this.accounts,
    required this.dataStore,
    required this.analytics,
  });

  final AccountRepository accounts;

  /// Holds the "setup done" flag.
  final HiveDataStore dataStore;

  final AnalyticsService analytics;

  /// Saves [account], unless the user's accounts arrived from another phone
  /// meanwhile (no second "Main account"), then marks the setup done.
  Future<void> create(Account account) async {
    if (!dataStore.didAddFirstAccount()) {
      await accounts.addEditAccount(account);
      analytics.track(AnalyticsEvent.firstAccountCreated);
    }
    // Set the flag only once the account exists: the router redirect
    // reacts to it and leaves the setup flow.
    await dataStore.setDidAddFirstAccount(true);
  }
}

final firstAccountServiceProvider = Provider<FirstAccountService>(
  (ref) => FirstAccountService(
    accounts: ref.watch(accountsRepositoryProvider),
    dataStore: ref.watch(dataStoreProvider),
    analytics: ref.watch(analyticsServiceProvider),
  ),
);
