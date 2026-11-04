import 'package:expense_tracker/features/account/domain/balance_calculator.dart';
import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/goals/domain/savings_goal.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/domain/reminder_frequency_option_adapter.dart';
import 'package:expense_tracker/features/reminder/domain/time_of_day_adapter.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/transaction_type_adapter.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/color_adapter.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/models/exchange_rates.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Local storage. Each signed-in user has their own boxes (named
/// `<box>_<uid>`), opened by [openSession]; preferences and the exchange
/// rates cache are shared by the device.
class HiveDataStore {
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
    if (path == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(path);
    }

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

    await Hive.openBox<String>(preferencesBoxName);
    await Hive.openBox<ExchangeRates>(exchangeRateBoxName);
  }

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
    }
    return attachments;
  }

  Box<String> get preferences => Hive.box<String>(preferencesBoxName);

  bool get wasOnboarded => preferences.get(onboardedKey) == 'true';

  Future<void> _openUserBoxes(String uid) async {
    String name(String base) => userBoxName(base, uid);
    await Hive.openBox<Transaction>(name(transactionBoxName));
    await Hive.openBox<Category>(name(categoryBoxName));
    await Hive.openBox<Account>(name(accountBoxName));
    await Hive.openBox<bool>(name(flagBoxName));
    await Hive.openBox(name(defaultCurrencyBoxName));
    await Hive.openBox<Reminder>(name(reminderBoxName));
    await Hive.openBox<Transfer>(name(transferBoxName));
    await Hive.openBox<Budget>(name(budgetBoxName));
    await Hive.openBox<RecurringTransaction>(name(recurringBoxName));
    await Hive.openBox<SavingsGoal>(name(goalBoxName));
    await Hive.openBox<GoalContribution>(name(goalContributionBoxName));
    await Hive.openBox<Debt>(name(debtBoxName));
    await Hive.openBox<DebtPayment>(name(debtPaymentBoxName));
  }

  /// Until accounts were separated, everything lived in boxes without a
  /// uid. Copies it into [uid]'s (empty) boxes, then deletes the old boxes:
  /// only after the copy, so an interruption can't lose anything.
  Future<void> _claimLegacyData(String uid) async {
    if (preferences.get(legacyDataClaimedKey) == 'true') return;

    final userHasData =
        box<Account>(accountBoxName).isNotEmpty ||
        box<Transaction>(transactionBoxName).isNotEmpty;

    if (!userHasData) {
      await _copyLegacy<Transaction>(transactionBoxName);
      await _copyLegacy<Category>(categoryBoxName);
      await _copyLegacy<Account>(accountBoxName);
      await _copyLegacy<Reminder>(reminderBoxName);
      await _copyLegacy<Transfer>(transferBoxName);
      await _copyLegacy<Budget>(budgetBoxName);
      await _copyLegacyMap<bool>(flagBoxName);
      await _copyLegacyMap<dynamic>(defaultCurrencyBoxName);
    }

    await preferences.put(legacyDataClaimedKey, 'true');
    for (final base in const [
      transactionBoxName,
      categoryBoxName,
      accountBoxName,
      reminderBoxName,
      transferBoxName,
      budgetBoxName,
      flagBoxName,
      defaultCurrencyBoxName,
      // Opened by older versions but never used.
      'color',
      'typeTransaction',
      'currency',
      'frequencyOptions',
      'timeOfDay',
    ]) {
      if (await Hive.boxExists(base)) await Hive.deleteBoxFromDisk(base);
    }
  }

  Future<void> _copyLegacy<T>(String base) async {
    if (!await Hive.boxExists(base)) return;
    final legacy = await Hive.openBox<T>(base);
    // addAll keeps the order (accounts, categories are shown in it).
    await box<T>(base).addAll(legacy.values);
  }

  Future<void> _copyLegacyMap<T>(String base) async {
    if (!await Hive.boxExists(base)) return;
    final legacy = await Hive.openBox<T>(base);
    await box<T>(base).putAll(legacy.toMap());
  }

  /// Transactions and transfers used to embed full Account/Category copies.
  /// Their adapters still read that old format; rewriting every record once
  /// stores it in the new id-based format.
  Future<void> _migrateToIdReferences() async {
    final flags = box<bool>(flagBoxName);
    if (flags.get(idReferencesMigrationKey) ?? false) return;

    final transactions = box<Transaction>(transactionBoxName);
    await transactions.putAll(transactions.toMap());

    final transfers = box<Transfer>(transferBoxName);
    await transfers.putAll(transfers.toMap());

    await flags.put(idReferencesMigrationKey, true);
  }

  /// Accounts saved before opening balances existed: derive it from the
  /// current balance minus what transactions and transfers changed.
  Future<void> _migrateOpeningBalances() async {
    final flags = box<bool>(flagBoxName);
    if (flags.get(openingBalanceMigrationKey) ?? false) return;

    final effects = BalanceCalculator.effects(
      box<Transaction>(transactionBoxName).values,
      box<Transfer>(transferBoxName).values,
    );
    final accounts = box<Account>(accountBoxName);
    for (var i = 0; i < accounts.length; i++) {
      final account = accounts.getAt(i)!;
      await accounts.putAt(
        i,
        account.copyWith(
          openingBalance: BalanceCalculator.openingOf(account, effects),
        ),
      );
    }
    await flags.put(openingBalanceMigrationKey, true);
  }

  static final _usd = Currency(
    code: "USD",
    name: "United States Dollar",
    symbol: '\$',
  );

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
