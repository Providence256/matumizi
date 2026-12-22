import 'dart:async';

import 'package:matumizi/src/features/currency/data/exchange_rate_local_repository.dart';
import 'package:matumizi/src/features/currency/data/exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExchangeRateService {
  ExchangeRateService({
    required this.localRepository,
    required this.remoteRepository,
    this.retryDelays = defaultRetryDelays,
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final ExchangeRateLocalRepository localRepository;
  final ExchangeRateRemoteRepository remoteRepository;

  /// After a failed request, the waits before trying again: the network
  /// often comes back within a few minutes (lift, tunnel, weak signal).
  static const defaultRetryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
  ];
  final List<Duration> retryDelays;
  final Future<void> Function(Duration) _wait;

  /// The refresh under way, if any: one at a time, whoever asks.
  Future<void>? _refreshing;
  final _onRefreshed = <void Function()>{};

  /// The cached rates while they are current. Once they are out of date,
  /// still the cached ones, at once, while fresh ones are fetched in the
  /// background (tried again after [retryDelays] if the network fails):
  /// offline, the network would only delay the screen to end up with the
  /// same rates. With nothing cached, waits for the network; if it fails,
  /// the error is returned and the background tries go on.
  /// [onRefreshed] runs when fresh rates have been saved.
  Future<ExchangeRates> getLatestRates(
    String baseCurrency, {
    void Function()? onRefreshed,
  }) async {
    final cached = localRepository.getCachedRates();
    if (cached == null) {
      try {
        return await _fetch(baseCurrency);
      } catch (_) {
        _refreshInBackground(baseCurrency, onRefreshed, retriesOnly: true);
        rethrow;
      }
    }
    if (!localRepository.isCacheValid(cached)) {
      _refreshInBackground(baseCurrency, onRefreshed);
    }
    return cached;
  }

  void _refreshInBackground(
    String baseCurrency,
    void Function()? onRefreshed, {
    bool retriesOnly = false,
  }) {
    if (onRefreshed != null) _onRefreshed.add(onRefreshed);
    _refreshing ??= _refresh(
      baseCurrency,
      retriesOnly: retriesOnly,
    ).whenComplete(() => _refreshing = null);
  }

  Future<void> _refresh(
    String baseCurrency, {
    required bool retriesOnly,
  }) async {
    final delays = [if (!retriesOnly) Duration.zero, ...retryDelays];
    for (final delay in delays) {
      if (delay > Duration.zero) await _wait(delay);
      try {
        final fresh = await _fetch(baseCurrency);
        // Never loops: the fresh rates are current, so the next read
        // returns them without fetching.
        if (localRepository.isCacheValid(fresh)) {
          final listeners = [..._onRefreshed];
          _onRefreshed.clear();
          for (final listener in listeners) {
            try {
              listener();
            } on StateError {
              // Its screen has closed in the meantime: nothing to update.
            }
          }
        }
        return;
      } catch (_) {
        // Offline: the cached rates stay; tried again after the next delay.
      }
    }
  }

  Future<ExchangeRates> _fetch(String baseCurrency) async {
    final rates = await remoteRepository.fetchExchangeRates(baseCurrency);
    await localRepository.saveRates(rates);
    return rates;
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
  return service.getLatestRates(baseCurrency, onRefreshed: ref.invalidateSelf);
});

/// The day the rates for [baseCurrency] are from, when they are out of date
/// (no network to update them): shown next to converted amounts. Null while
/// they are current.
final staleRatesDateProvider = Provider.autoDispose.family<DateTime?, String>((
  ref,
  baseCurrency,
) {
  final rates = ref.watch(exchangeRatesProvider(baseCurrency)).value;
  if (rates == null) return null;
  final local = ref.watch(exchangeRateLocalRepositoryProvider);
  return local.isCacheValid(rates) ? null : rates.publishedAt;
});
