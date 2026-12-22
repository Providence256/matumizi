part of 'hive_data_store.dart';

/// One-off changes to data saved by older versions, run when a user's
/// boxes are opened (see [HiveDataStore.openSession]).
extension _Migrations on HiveDataStore {
  /// Until accounts were separated, everything lived in boxes without a
  /// uid. Copies it into [uid]'s (empty) boxes, then deletes the old boxes:
  /// only after the copy, so an interruption can't lose anything.
  Future<void> _claimLegacyData(String uid) async {
    if (preferences.get(HiveDataStore.legacyDataClaimedKey) == 'true') return;

    final userHasData =
        box<Account>(HiveDataStore.accountBoxName).isNotEmpty ||
        box<Transaction>(HiveDataStore.transactionBoxName).isNotEmpty;

    if (!userHasData) {
      await _copyLegacy<Transaction>(HiveDataStore.transactionBoxName);
      await _copyLegacy<Category>(HiveDataStore.categoryBoxName);
      await _copyLegacy<Account>(HiveDataStore.accountBoxName);
      await _copyLegacy<Reminder>(HiveDataStore.reminderBoxName);
      await _copyLegacy<Transfer>(HiveDataStore.transferBoxName);
      await _copyLegacy<Budget>(HiveDataStore.budgetBoxName);
      await _copyLegacyMap<bool>(HiveDataStore.flagBoxName);
      await _copyLegacyMap<dynamic>(HiveDataStore.defaultCurrencyBoxName);
    }

    await preferences.put(HiveDataStore.legacyDataClaimedKey, 'true');
    for (final base in const [
      HiveDataStore.transactionBoxName,
      HiveDataStore.categoryBoxName,
      HiveDataStore.accountBoxName,
      HiveDataStore.reminderBoxName,
      HiveDataStore.transferBoxName,
      HiveDataStore.budgetBoxName,
      HiveDataStore.flagBoxName,
      HiveDataStore.defaultCurrencyBoxName,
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
    final flags = box<bool>(HiveDataStore.flagBoxName);
    if (flags.get(HiveDataStore.idReferencesMigrationKey) ?? false) return;

    final transactions = box<Transaction>(HiveDataStore.transactionBoxName);
    await transactions.putAll(transactions.toMap());

    final transfers = box<Transfer>(HiveDataStore.transferBoxName);
    await transfers.putAll(transfers.toMap());

    await flags.put(HiveDataStore.idReferencesMigrationKey, true);
  }

  /// Accounts saved before opening balances existed: derive it from the
  /// current balance minus what transactions and transfers changed.
  Future<void> _migrateOpeningBalances() async {
    final flags = box<bool>(HiveDataStore.flagBoxName);
    if (flags.get(HiveDataStore.openingBalanceMigrationKey) ?? false) return;

    final effects = BalanceCalculator.effects(
      box<Transaction>(HiveDataStore.transactionBoxName).values,
      box<Transfer>(HiveDataStore.transferBoxName).values,
    );
    final accounts = box<Account>(HiveDataStore.accountBoxName);
    for (var i = 0; i < accounts.length; i++) {
      final account = accounts.getAt(i)!;
      await accounts.putAt(
        i,
        account.copyWith(
          openingBalance: BalanceCalculator.openingOf(account, effects),
        ),
      );
    }
    await flags.put(HiveDataStore.openingBalanceMigrationKey, true);
  }
}
