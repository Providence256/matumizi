import 'package:matumizi/src/features/account/data/account_adapter.dart';
import 'package:matumizi/src/features/budget/data/budget_adapter.dart';
import 'package:matumizi/src/features/category/data/category_adapter.dart';
import 'package:matumizi/src/features/currency/data/currency_adapter.dart';
import 'package:matumizi/src/features/currency/data/exchange_rates_adapter.dart';
import 'package:matumizi/src/features/debts/data/debt_adapters.dart';
import 'package:matumizi/src/features/goals/data/savings_goal_adapters.dart';
import 'package:matumizi/src/features/recurring/data/recurring_transaction_adapter.dart';
import 'package:matumizi/src/features/reminder/data/reminder_adapter.dart';
import 'package:matumizi/src/features/transaction/data/transaction_adapter.dart';
import 'package:matumizi/src/features/transfer/data/transfer_adapter.dart';
import 'package:matumizi/src/features/account/domain/balance_calculator.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/data/reminder_frequency_option_adapter.dart';
import 'package:matumizi/src/features/reminder/data/time_of_day_adapter.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/transaction/data/transaction_type_adapter.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/utils/local_storage/adapters/color_adapter.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/utils/local_storage/hive_encryption.dart';
import 'package:path_provider/path_provider.dart';

part 'hive_migrations.dart';

/// Local storage. Each signed-in user has their own boxes (named
/// `<box>_<uid>`), opened by [openSession]; preferences and the exchange
/// rates cache are shared by the device.
///
/// With [keys] (the app), the users' boxes are encrypted, the key kept in
/// it: see [HiveEncryption]. Tests leave it out, and the boxes plain.
class HiveDataStore {
  HiveDataStore({SecureStore? keys, ErrorLogger logger = const ErrorLogger()})
    : _keys = keys,
      _logger = logger;

  final SecureStore? _keys;
  final ErrorLogger _logger;
  HiveEncryption? _encryption;

  // Per-user boxes.
  static const transactionBoxName = 'transaction';
  static const categoryBoxName = 'category';
  static const accountBoxName = 'accountName';
  static const flagBoxName = 'flags';
  static const defaultCurrencyBoxName = 'defaultCurreny';
  static const reminderBoxName = 'reminder';
  static const transferBoxName = 'tranfer';
  static const budgetBoxName = 'budgets';
  static const recurringBoxName = 'recurring';
  static const goalBoxName = 'goals';
  static const goalContributionBoxName = 'goalContributions';
  static const debtBoxName = 'debts';
  static const debtPaymentBoxName = 'debtPayments';

  /// Receipt photos waiting to go to the cloud (or to be deleted there),
  /// by file name: see AttachmentSync.
  static const attachmentSyncBoxName = 'attachmentSync';

  // Device-wide boxes.
  static const preferencesBoxName = 'preferences';
  static const exchangeRateBoxName = 'exchangeRates';

  static const didAddFirstAccountKey = 'didAddFirstAccount';
  static const defaultCurrencyKey = 'defaultcurrencyKey';
  static const idReferencesMigrationKey = 'idReferencesMigrationDone';
  static const openingBalanceMigrationKey = 'openingBalanceMigrationDone';

  /// Device flag: someone already went through onboarding here, so a
  /// signed-out user lands on the sign-in screen.
  static const onboardedKey = 'onboarded';

  /// Device flag: the data saved before accounts were separated has been
  /// given to a user (see [_claimLegacyData]).
  static const legacyDataClaimedKey = 'legacyDataClaimed';

  static String userBoxName(String base, String uid) => '${base}_$uid';

  String? _uid;

  /// The user whose boxes are in use, or null when signed out.
  String? get uid => _uid;

  /// One of the signed-in user's boxes.
  Box<T> box<T>(String base) {
    final uid = _uid;
    if (uid == null) throw StateError('No user session: sign in first');
    return Hive.box<T>(userBoxName(base, uid));
  }

  /// [path] is for tests (a temporary folder); the app uses the default
  /// documents folder.
  Future<void> init({String? path}) async {
    // Hive.initFlutter's folder, kept: encryption works on the files.
    final directory = path ?? (await getApplicationDocumentsDirectory()).path;
    Hive.init(directory);

    void register<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter<T>(adapter);
      }
    }

    register<Transaction>(TransactionAdapter());
    register<Category>(CategoryAdapter());
    register<Color>(ColorAdapter());
    register<TransactionType>(TransactionTypeAdapter());
    register<Account>(AccountAdapter());
    register<Currency>(CurrencyAdapter());
    register<ExchangeRates>(ExchangeRatesAdapter());
    register<Reminder>(ReminderAdapter());
    register<Transfer>(TransferAdapter());
    register<FrequencyOptions>(ReminderFrequencyOptionAdapter());
    register<TimeOfDay>(TimeOfDayAdapter());
    register<Budget>(BudgetAdapter());
    register<RecurringTransaction>(RecurringTransactionAdapter());
    register<SavingsGoal>(SavingsGoalAdapter());
    register<GoalContribution>(GoalContributionAdapter());
    register<Debt>(DebtAdapter());
    register<DebtPayment>(DebtPaymentAdapter());

    final preferences = await openBoxSafely<String>(
      preferencesBoxName,
      logger: _logger,
    );
    await openBoxSafely<ExchangeRates>(exchangeRateBoxName, logger: _logger);

    final keys = _keys;
    if (keys != null) {
      final encryption = HiveEncryption(
        keys: keys,
        state: preferences,
        directory: directory,
        logger: _logger,
      );
      await encryption.init();
      _encryption = encryption;
    }
  }

  Future<Box<T>> _open<T>(String name) =>
      _encryption?.open<T>(name) ?? openBoxSafely<T>(name, logger: _logger);

  /// Opens [uid]'s boxes and makes them the current ones. The first user
  /// to sign in after the update receives the data saved before accounts
  /// were separated.
  Future<void> openSession(String uid) async {
    await _openUserBoxes(uid);
    _uid = uid;
    await _claimLegacyData(uid);
    await _migrateToIdReferences();
    await _migrateOpeningBalances();
    await preferences.put(onboardedKey, 'true');
  }

  /// Boxes stay open (reopening is costly and listeners may still hold
  /// them); they just stop being the current ones.
  void closeSession() => _uid = null;

  static const _userBoxes = [
    transactionBoxName,
    categoryBoxName,
    accountBoxName,
    flagBoxName,
    defaultCurrencyBoxName,
    reminderBoxName,
    transferBoxName,
    budgetBoxName,
    recurringBoxName,
    goalBoxName,
    goalContributionBoxName,
    debtBoxName,
    debtPaymentBoxName,
    attachmentSyncBoxName,
  ];

  /// Erases every box of [uid] from this device (account deletion).
  /// Returns the attachments their transactions referenced, so the caller
  /// can delete the files too.
  Future<List<String>> deleteUserData(String uid) async {
    if (_uid == uid) closeSession();

    final transactions = userBoxName(transactionBoxName, uid);
    final attachments = Hive.isBoxOpen(transactions)
        ? [
            for (final t in Hive.box<Transaction>(transactions).values)
              ...t.images,
          ]
        : <String>[];

    for (final base in _userBoxes) {
      // Closes the box first if it is open.
      await Hive.deleteBoxFromDisk(userBoxName(base, uid));
      await _encryption?.forget(userBoxName(base, uid));
    }
    return attachments;
  }

  Box<String> get preferences => Hive.box<String>(preferencesBoxName);

  bool get wasOnboarded => preferences.get(onboardedKey) == 'true';

  Future<void> _openUserBoxes(String uid) async {
    String name(String base) => userBoxName(base, uid);
    await _open<Transaction>(name(transactionBoxName));
    await _open<Category>(name(categoryBoxName));
    await _open<Account>(name(accountBoxName));
    await _open<bool>(name(flagBoxName));
    await _open<dynamic>(name(defaultCurrencyBoxName));
    await _open<Reminder>(name(reminderBoxName));
    await _open<Transfer>(name(transferBoxName));
    await _open<Budget>(name(budgetBoxName));
    await _open<RecurringTransaction>(name(recurringBoxName));
    await _open<SavingsGoal>(name(goalBoxName));
    await _open<GoalContribution>(name(goalContributionBoxName));
    await _open<Debt>(name(debtBoxName));
    await _open<DebtPayment>(name(debtPaymentBoxName));
    await _open<String>(name(attachmentSyncBoxName));
  }

  static final _usd = Currency(
    code: "USD",
    name: "United States Dollar",
    symbol: '\$',
  );

  /// Each change of the default currency, made here or not (sync from
  /// another phone, restore). Nothing while signed out.
  Stream<Currency> watchDefaultCurrency() {
    if (_uid == null) return const Stream.empty();
    return box(
      defaultCurrencyBoxName,
    ).watch(key: defaultCurrencyKey).map((_) => getDefaultCurrency());
  }

  Currency getDefaultCurrency() {
    if (_uid == null) return _usd;
    final currency = box(
      defaultCurrencyBoxName,
    ).get(defaultCurrencyKey, defaultValue: _usd);
    return currency as Currency;
  }

  Future<void> setDefaultCurrency(Currency currency) async {
    await box(defaultCurrencyBoxName).put(defaultCurrencyKey, currency);
  }

  Future<void> createAccount(Account account) async {
    final accounts = box<Account>(accountBoxName);
    final index = accounts.values.toList().indexWhere(
      (a) => a.id == account.id,
    );
    if (index >= 0) {
      await accounts.putAt(index, account);
    } else {
      await accounts.add(account);
    }
  }

  ValueListenable<Box<Account>> accountListenable() =>
      box<Account>(accountBoxName).listenable();

  Future<void> setDidAddFirstAccount(bool value) async {
    await box<bool>(flagBoxName).put(didAddFirstAccountKey, value);
  }

  /// Setup done: the flag, or simply an account (synced from another
  /// phone before the flag itself arrived).
  bool didAddFirstAccount() {
    if (_uid == null) return false;
    return (box<bool>(flagBoxName).get(didAddFirstAccountKey) ?? false) ||
        box<Account>(accountBoxName).isNotEmpty;
  }
}

final dataStoreProvider = Provider<HiveDataStore>((ref) {
  throw UnimplementedError();
});
