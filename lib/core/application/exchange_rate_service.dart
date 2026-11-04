import 'package:expense_tracker/core/data/exchange_rate/local_repository/exchange_rate_local_repository.dart';
import 'package:expense_tracker/core/data/exchange_rate/remote_repository/exchange_rate_remote_repository.dart';
import 'package:expense_tracker/models/exchange_rates.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExchangeRateService {
  ExchangeRateService({
    required this.localRepository,
    required this.remoteRepository,
  });

  final ExchangeRateLocalRepository localRepository;
  final ExchangeRateRemoteRepository remoteRepository;

  Future<ExchangeRates> getLatestRates(String baseCurrency) async {
    final localdata = localRepository.getCachedRates();

    if (localdata != null && localRepository.isCacheValid(localdata)) {
      return localdata;
    }

    try {
      final remoteData = await remoteRepository.fetchExchangeRates(
        baseCurrency,
      );

      await localRepository.saveRates(remoteData);

      return remoteData;
    } catch (e) {
      if (localdata != null) {
        return localdata;
      }
      rethrow;
    }
  }
}

final exchangeRateProvider = Provider<ExchangeRateService>((ref) {
  final localRepo = ref.watch(exchangeRateLocalRepositoryProvider);
  final remoteRepo = ref.watch(exchangeRateRemoteRepositoryProvider);

  return ExchangeRateService(
    localRepository: localRepo,
    remoteRepository: remoteRepo,
  );
});

final exchangeRatesProvider = FutureProvider.family<ExchangeRates, String>((
  ref,
  baseCurrency,
) {
  final service = ref.watch(exchangeRateProvider);
  return service.getLatestRates(baseCurrency);
});
