import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/account/application/default_account_name.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'accounts_service.g.dart';

/// Every account of the user, kept up to date with the repository. The
/// default account's name follows the app's language (see
/// [withLocalizedName]).
@Riverpod(keepAlive: true, name: 'accountsProvider')
class AccountController extends _$AccountController {
  @override
  List<Account> build() {
    final repository = ref.watch(accountsRepositoryProvider);
    final l10n = ref.watch(appLocalizationsProvider);
    List<Account> shown(List<Account> accounts) => [
      for (final account in accounts) withLocalizedName(account, l10n),
    ];
    final subscription = repository.watchAll().listen(
      (accounts) => state = shown(accounts),
    );
    ref.onDispose(subscription.cancel);
    return shown(repository.getAll());
  }
}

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

/// Each account's share (0..1) of the money held, balances converted to
/// the default currency. Accounts in debt (or whose rate is unknown) count
/// as 0. Empty while the rates load or when nothing is held.
final accountSharesProvider = Provider<Map<String, double>>((ref) {
  final accounts = ref.watch(accountsProvider);
  final defaultCurrency = ref.watch(defaultCurrencyProvider);
  final rates = ref.watch(exchangeRatesProvider(defaultCurrency.code)).value;
  if (rates == null) return const {};
  final defaultRate = rates.rates[defaultCurrency.code];
  if (defaultRate == null) return const {};

  final converted = <String, double>{};
  for (final account in accounts) {
    final rate = account.currency.code == defaultCurrency.code
        ? defaultRate
        : rates.rates[account.currency.code];
    final value = rate == null ? 0.0 : account.balance * (defaultRate / rate);
    converted[account.id] = value > 0 ? value : 0;
  }
  final total = converted.values.fold<double>(0, (sum, v) => sum + v);
  if (total <= 0) return const {};
  return {for (final e in converted.entries) e.key: e.value / total};
});
