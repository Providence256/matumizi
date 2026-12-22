import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_controller.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/transfer/presentation/transfer_form_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The amount typed in the transaction form, converted to the account's
/// currency. 0 when no conversion is needed or the rate is unknown.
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

/// The amount typed in the transfer form, converted to the receiving
/// account's currency.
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
