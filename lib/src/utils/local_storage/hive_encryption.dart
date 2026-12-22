import 'dart:convert';
import 'dart:io';

import 'package:hive/hive.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';

/// Encrypts the users' boxes (AES-256). The key stays in the phone's secure
/// storage (Keychain, Keystore); where each box stands is written in [state]
/// (the device's preferences box, not encrypted).
///
/// A plain box is encrypted once, the first time it is opened: copied into
/// an encrypted box, which then takes its place. An interruption at any
/// point loses nothing: the next opening picks up where it stopped.
class HiveEncryption {
  HiveEncryption({
    required SecureStore keys,
    required Box<String> state,
    required String directory,
    required ErrorLogger logger,
  }) : _keys = keys,
       _state = state,
       _directory = directory,
       _logger = logger;

  static const keyName = 'hive_encryption_key';

  final SecureStore _keys;
  final Box<String> _state;
  final String _directory;
  final ErrorLogger _logger;
  HiveAesCipher? _cipher;

  HiveAesCipher get _requireCipher =>
      _cipher ?? (throw StateError('HiveEncryption.init() not called'));

  /// Reads the key, or makes one. Without it, boxes encrypted before can't
  /// be read: on a new phone restored from a backup (the key is left out of
  /// it, see 2.5). They are deleted, and the data comes back from the cloud.
  Future<void> init() async {
    final stored = await _keys.read(keyName);
    if (stored != null) {
      _cipher = HiveAesCipher(base64Decode(stored));
      return;
    }
    await _dropUnreadable();
    final key = Hive.generateSecureKey();
    await _keys.write(keyName, base64Encode(key));
    _cipher = HiveAesCipher(key);
  }

  /// Opens [name] encrypted, after encrypting it if it was still plain.
  Future<Box<T>> open<T>(String name) async {
    if (Hive.isBoxOpen(name)) return Hive.box<T>(name);
    try {
      await _encrypt<T>(name);
    } catch (e, st) {
      // Left plain for now (the copy is dropped): tried again next time.
      _logger.logError(e, st, message: 'Encrypt box $name', expected: true);
      return openBoxSafely<T>(name, logger: _logger);
    }
    return openBoxSafely<T>(name, cipher: _requireCipher, logger: _logger);
  }

  /// Forgets [name] (its files are deleted by the caller).
  Future<void> forget(String name) => _state.delete(_stateKey(name));

  /// Whether [name] is stored encrypted.
  bool isEncrypted(String name) => _state.get(_stateKey(name)) == _done;

  static const _copied = 'copied';
  static const _done = 'done';
  static String _stateKey(String name) => 'encrypted:${name.toLowerCase()}';
  static String _copyName(String name) => '${name}_encrypting';

  Future<void> _encrypt<T>(String name) async {
    final stage = _state.get(_stateKey(name));
    if (stage == _done) return;
    if (stage == _copied) return _swap(name);

    // A new box is created encrypted.
    if (!await Hive.boxExists(name)) {
      await _state.put(_stateKey(name), _done);
      return;
    }

    // A copy left by an interrupted run may be incomplete: start again.
    final copyName = _copyName(name);
    await Hive.deleteBoxFromDisk(copyName);
    final plain = await Hive.openBox<T>(name);
    final copy = await Hive.openBox<T>(copyName, encryptionCipher: _cipher);
    // Same keys: the order (sorted keys) and the next auto key are kept.
    await copy.putAll(plain.toMap());
    await copy.close();
    await plain.close();
    await _state.put(_stateKey(name), _copied);
    await _swap(name);
  }

  /// The complete encrypted copy replaces the plain box.
  Future<void> _swap(String name) async {
    final copy = _file(_copyName(name), 'hive');
    if (await copy.exists()) {
      final original = _file(name, 'hive');
      if (await original.exists()) await original.delete();
      await copy.rename(original.path);
      final lock = _file(_copyName(name), 'lock');
      if (await lock.exists()) await lock.delete();
    }
    await _state.put(_stateKey(name), _done);
  }

  /// Hive's file for [name] (it lowercases names).
  File _file(String name, String extension) =>
      File('$_directory/${name.toLowerCase()}.$extension');

  Future<void> _dropUnreadable() async {
    final stale = _state.keys
        .whereType<String>()
        .where((key) => key.startsWith('encrypted:'))
        .toList();
    if (stale.isEmpty) return;
    _logger.logError(
      StateError('Encryption key missing for ${stale.length} boxes'),
      null,
      message: 'Hive encryption key (restored backup?): local data reset',
      expected: true,
    );
    for (final key in stale) {
      final name = key.substring('encrypted:'.length);
      await Hive.deleteBoxFromDisk(name);
      await Hive.deleteBoxFromDisk(_copyName(name));
      await _state.delete(key);
    }
  }
}

/// Opens [name]; a box that can't be read is logged, deleted and made
/// again, empty (a user's data then comes back from the cloud), instead of
/// keeping the app from starting.
Future<Box<T>> openBoxSafely<T>(
  String name, {
  HiveCipher? cipher,
  required ErrorLogger logger,
}) async {
  try {
    return await Hive.openBox<T>(name, encryptionCipher: cipher);
  } catch (e, st) {
    logger.logError(e, st, message: 'Open box $name: unreadable, reset');
    await Hive.deleteBoxFromDisk(name);
    return Hive.openBox<T>(name, encryptionCipher: cipher);
  }
}
