import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/currency/data/exchange_rate_local_repository.dart';
import 'package:matumizi/src/features/currency/data/exchange_rate_remote_repository.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';

int get _now => DateTime.now().millisecondsSinceEpoch ~/ 1000;

ExchangeRates rates(double eur, {required bool current}) => ExchangeRates(
  base: 'USD',
  rates: {'USD': 1, 'EUR': eur},
  nextUpdateUnix: current ? _now + 3600 : _now - 3600,
);

class FakeLocal implements ExchangeRateLocalRepository {
  FakeLocal(this.cached);
  ExchangeRates? cached;

  @override
  ExchangeRates? getCachedRates() => cached;

  @override
  Future<void> saveRates(ExchangeRates rates) async => cached = rates;

  @override
  bool isCacheValid(ExchangeRates rates) => _now < rates.nextUpdateUnix;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Answers each request with the next of [answers]: rates, or an error.
class ScriptedRemote implements ExchangeRateRemoteRepository {
  ScriptedRemote(this.answers);
  final List<Object> answers;
  var calls = 0;

  @override
  Future<ExchangeRates> fetchExchangeRates(String baseCurrency) async {
    final answer = answers[calls++];
    if (answer is ExchangeRates) return answer;
    throw answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeRemote implements ExchangeRateRemoteRepository {
  /// Completed by the test: the network answers when it decides.
  final response = Completer<ExchangeRates>();
  var calls = 0;

  @override
  Future<ExchangeRates> fetchExchangeRates(String baseCurrency) {
    calls++;
    return response.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('current cached rates: no network', () async {
    final remote = FakeRemote();
    final service = ExchangeRateService(
      localRepository: FakeLocal(rates(0.9, current: true)),
      remoteRepository: remote,
    );

    expect((await service.getLatestRates('USD')).rates['EUR'], 0.9);
    expect(remote.calls, 0);
  });

  test('out-of-date rates are served at once, then refreshed', () async {
    final local = FakeLocal(rates(0.9, current: false));
    final remote = FakeRemote();
    var refreshed = 0;
    final service = ExchangeRateService(
      localRepository: local,
      remoteRepository: remote,
    );

    // The network hasn't answered: the old rates come back anyway.
    final served = await service.getLatestRates(
      'USD',
      onRefreshed: () => refreshed++,
    );
    expect(served.rates['EUR'], 0.9);
    expect(remote.calls, 1);

    remote.response.complete(rates(0.8, current: true));
    await Future<void>.delayed(Duration.zero);
    expect(local.cached!.rates['EUR'], 0.8);
    expect(refreshed, 1);
  });

  test('offline with out-of-date rates: they stay, no error', () async {
    final remote = FakeRemote();
    var refreshed = 0;
    final service = ExchangeRateService(
      localRepository: FakeLocal(rates(0.9, current: false)),
      remoteRepository: remote,
      retryDelays: const [],
    );

    final served = await service.getLatestRates(
      'USD',
      onRefreshed: () => refreshed++,
    );
    remote.response.completeError(Exception('offline'));
    await Future<void>.delayed(Duration.zero);

    expect(served.rates['EUR'], 0.9);
    expect(refreshed, 0);
  });

  test('nothing cached: waits for the network, and fails offline', () async {
    final remote = FakeRemote();
    final service = ExchangeRateService(
      localRepository: FakeLocal(null),
      remoteRepository: remote,
      retryDelays: const [],
    );

    final future = service.getLatestRates('USD');
    remote.response.completeError(Exception('offline'));
    await expectLater(future, throwsException);
  });

  group('the network failed', () {
    final waits = <Duration>[];
    Future<void> wait(Duration d) async => waits.add(d);
    setUp(waits.clear);

    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    test('out-of-date rates: tried again later, until it works', () async {
      final local = FakeLocal(rates(0.9, current: false));
      final remote = ScriptedRemote([
        Exception('offline'),
        Exception('offline'),
        rates(0.8, current: true),
      ]);
      var refreshed = 0;
      final service = ExchangeRateService(
        localRepository: local,
        remoteRepository: remote,
        wait: wait,
      );

      await service.getLatestRates('USD', onRefreshed: () => refreshed++);
      await settle();

      expect(remote.calls, 3);
      expect(waits, ExchangeRateService.defaultRetryDelays.take(2));
      expect(local.cached!.rates['EUR'], 0.8);
      expect(refreshed, 1);
    });

    test('offline for good: a few tries, then it stops', () async {
      final remote = ScriptedRemote(List.filled(4, Exception('offline')));
      final service = ExchangeRateService(
        localRepository: FakeLocal(rates(0.9, current: false)),
        remoteRepository: remote,
        wait: wait,
      );

      await service.getLatestRates('USD');
      await settle();
      expect(remote.calls, 4); // Once, then once per delay.
    });

    test(
      'nothing cached: the error now, the rates as soon as they come',
      () async {
        final local = FakeLocal(null);
        final remote = ScriptedRemote([
          Exception('offline'),
          rates(0.8, current: true),
        ]);
        var refreshed = 0;
        final service = ExchangeRateService(
          localRepository: local,
          remoteRepository: remote,
          wait: wait,
        );

        await expectLater(
          service.getLatestRates('USD', onRefreshed: () => refreshed++),
          throwsException,
        );
        await settle();
        expect(local.cached!.rates['EUR'], 0.8);
        expect(refreshed, 1);
      },
    );

    test('several screens asking: one series of tries, all told', () async {
      final waitForever = Completer<void>();
      final remote = ScriptedRemote([
        Exception('offline'),
        rates(0.8, current: true),
      ]);
      final told = <String>[];
      final service = ExchangeRateService(
        localRepository: FakeLocal(rates(0.9, current: false)),
        remoteRepository: remote,
        wait: (_) => waitForever.future,
      );

      await service.getLatestRates('USD', onRefreshed: () => told.add('a'));
      await service.getLatestRates('EUR', onRefreshed: () => told.add('b'));
      await settle();
      expect(remote.calls, 1);

      waitForever.complete();
      await settle();
      expect(remote.calls, 2);
      expect(told, ['a', 'b']);
    });
  });

  test('the day of the rates, also for rates cached by older versions', () {
    final next = DateTime(2026, 12, 13).millisecondsSinceEpoch ~/ 1000;
    final last = DateTime(2026, 12, 12, 1).millisecondsSinceEpoch ~/ 1000;
    ExchangeRates make({int? lastUpdate}) => ExchangeRates(
      base: 'USD',
      rates: const {'USD': 1},
      nextUpdateUnix: next,
      lastUpdateUnix: lastUpdate,
    );
    expect(make(lastUpdate: last).publishedAt, DateTime(2026, 12, 12, 1));
    expect(make().publishedAt, DateTime(2026, 12, 12));
    expect(
      ExchangeRates.fromJson({
        'base_code': 'USD',
        'time_next_update_unix': next,
        'time_last_update_unix': last,
        'rates': {'USD': 1},
      }).lastUpdateUnix,
      last,
    );
  });
}
