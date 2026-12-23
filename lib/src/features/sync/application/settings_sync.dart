import 'package:matumizi/src/features/sync/application/sync_failures.dart';
import 'dart:async';
import 'package:matumizi/src/features/sync/data/remote_store.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/sync/application/collection_sync.dart';

/// The user's settings that must follow them to another device: the
/// default currency, and whether they already set up their first account
/// (otherwise a new phone would send them through the setup again).
class SettingsSync implements SyncPart {
  SettingsSync({
    required this.remote,
    required this.currencyBox,
    required this.flags,
    required this.currencyKey,
    required this.didAddFirstAccountKey,
    SyncFailures? failures,
  }) : _failures = failures ?? SyncFailures();

  final SyncFailures _failures;

  static const collection = 'settings';
  static const docId = 'profile';

  final RemoteStore remote;
  final Box<dynamic> currencyBox;
  final Box<bool> flags;
  final String currencyKey;
  final String didAddFirstAccountKey;

  @override
  final serverSeen = Completer<void>();

  final _subscriptions = <StreamSubscription<dynamic>>[];
  String? _synced;

  Json get _local {
    final currency = currencyBox.get(currencyKey);
    return {
      'defaultCurrency': currency == null ? null : encodeCurrency(currency),
      'didAddFirstAccount': flags.get(didAddFirstAccountKey) ?? false,
    };
  }

  /// Defaults (not set up, no currency) say nothing: uploading them could
  /// overwrite the real settings another phone just sent.
  bool get _hasSettings =>
      currencyBox.get(currencyKey) != null ||
      (flags.get(didAddFirstAccountKey) ?? false);

  void _upload() {
    if (!_hasSettings) return;
    final data = _local;
    final json = canonicalJson(data);
    if (_synced == json) return;
    _synced = json;
    unawaited(remote.put(collection, docId, data).catchError(_logFailure));
  }

  @override
  void start({required void Function(String name) onChanged}) {
    _subscriptions
      ..add(currencyBox.watch(key: currencyKey).listen((_) => _upload()))
      ..add(flags.watch(key: didAddFirstAccountKey).listen((_) => _upload()))
      ..add(remote.watch(collection).listen(_onRemote, onError: _logFailure));
  }

  /// Offline: Firestore retries by itself. Refused: the user is told.
  void _logFailure(Object e, StackTrace st) =>
      _failures.report(e, st, where: 'Sync settings');

  Future<void> _onRemote(RemoteSnapshot snapshot) async {
    final doc = snapshot.docs.where((d) => d.id == docId).firstOrNull;
    final data = doc?.data;

    if (data != null) {
      _synced = canonicalJson(data);
      final currency = data['defaultCurrency'];
      if (currency != null &&
          canonicalJson(currency) != canonicalJson(_local['defaultCurrency'])) {
        await currencyBox.put(currencyKey, decodeCurrency(currency));
      }
      // Once set up, an account stays set up.
      if (data['didAddFirstAccount'] == true &&
          flags.get(didAddFirstAccountKey) != true) {
        await flags.put(didAddFirstAccountKey, true);
      }
      // The cloud knows less than this phone (e.g. another one uploaded
      // before this one): send what is known here.
      final remoteLacks =
          (currency == null && currencyBox.get(currencyKey) != null) ||
          (data['didAddFirstAccount'] != true &&
              (flags.get(didAddFirstAccountKey) ?? false));
      if (remoteLacks) {
        _synced = null;
        _upload();
      }
    }

    if (snapshot.fromServer && !serverSeen.isCompleted) {
      if (data == null) _upload();
      serverSeen.complete();
    }
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    if (!serverSeen.isCompleted) serverSeen.complete();
  }
}
