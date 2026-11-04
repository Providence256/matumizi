import 'dart:async';

import 'package:expense_tracker/core/application/exchange_rate_service.dart';
import 'package:expense_tracker/features/account/data/account_repository.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_controller.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/features/transfer/presentation/transfer_form_controller.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class AccountController extends StateNotifier<List<Account>> {
  AccountController(this.accountRepo) : super([]) {
    _loadAccounts();
  }

  final AccountRepository accountRepo;
  StreamSubscription<List<Account>>? _subscription;

  void _loadAccounts() {
    state = accountRepo.getAll();

    _subscription = accountRepo.watchAll().listen((accounts) {
      state = accounts;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final accountsProvider =
    StateNotifierProvider<AccountController, List<Account>>((ref) {
      final accountRepository = ref.watch(accountsRepositoryProvider);
      return AccountController(accountRepository);
    });

/// The account with this id, or null if it was deleted.
final accountByIdProvider = Provider.family<Account?, String>((ref, id) {
  final accounts = ref.watch(accountsProvider);
  for (final account in accounts) {
    if (account.id == id) return account;
  }
  return null;
});

final totalBalanceProvider = Provider<double>((ref) {
  final accounts = ref.watch(accountsProvider);

  final defaultCurrency = ref.watch(defaultCurrencyProvider);
  final ratesAsync = ref.watch(exchangeRatesProvider(defaultCurrency.code));

  return ratesAsync.maybeWhen(
    data: (rates) {
      double total = 0;
      final defaultRate = rates.rates[defaultCurrency.code];
      if (defaultRate == null) return 0;
      for (final acc in accounts) {
        if (acc.currency.code == defaultCurrency.code) {
          total += acc.balance;
        } else {
          final rate = rates.rates[acc.currency.code];
          if (rate != null) total += acc.balance * (defaultRate / rate);
        }
      }
      return total;
    },
    orElse: () => 0,
  );
});

final convertedAmountProvider = Provider.autoDispose<double>((ref) {
  final formData = ref.watch(transactionsFormProvider);
  final selectedCurrency = formData.currency;
  final accountCurrency = formData.account?.currency;
  final amount = formData.amount;

  if (selectedCurrency == null ||
      accountCurrency == null ||
      amount == null ||
      selectedCurrency.code == accountCurrency.code) {
    return 0.0;
  }

  final ratesAsync = ref.watch(exchangeRatesProvider(accountCurrency.code));

  return ratesAsync.maybeWhen(
    data: (rates) {
      final fromRate = rates.rates[selectedCurrency.code];
      final toRate = rates.rates[accountCurrency.code];

      if (fromRate == null || toRate == null) return 0.0;

      return amount * (toRate / fromRate);
    },
    orElse: () => 0.0,
  );
});

final transferConvertedAmountProvider = Provider.autoDispose
    .family<double, Transfer?>((ref, transfer) {
      final formData = ref.watch(transferFormProvider(transfer));
      final fromCurrency = formData.transferFrom?.currency;
      final toCurrency = formData.transferTo?.currency;
      final amount = formData.amountFrom;

      if (fromCurrency == null || toCurrency == null || amount == null) {
        return 0.0;
      }

      final ratesAsync = ref.watch(exchangeRatesProvider(toCurrency.code));

      return ratesAsync.maybeWhen(
        data: (rates) {
          final fromRate = rates.rates[fromCurrency.code];
          final toRate = rates.rates[toCurrency.code];

          if (fromRate == null || toRate == null) return 0.0;

          return amount * (toRate / fromRate);
        },
        orElse: () => 0.0,
      );
    });
