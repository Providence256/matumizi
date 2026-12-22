import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Where each account's profile photo is: its path relative to the
/// attachments folder, stored in the `preferences` box (one per uid).
class ProfilePhotoRepository {
  ProfilePhotoRepository(this._preferences);

  /// Folder of the photo files, inside the attachments folder.
  static const folder = 'profile';

  static String keyFor(String uid) => 'profilePhoto:$uid';

  final Box<String> _preferences;

  String? load(String uid) => _preferences.get(keyFor(uid));

  Future<void> save(String uid, String path) =>
      _preferences.put(keyFor(uid), path);

  Future<void> delete(String uid) => _preferences.delete(keyFor(uid));
}

final profilePhotoRepositoryProvider = Provider<ProfilePhotoRepository>(
  (ref) => ProfilePhotoRepository(
    Hive.box<String>(HiveDataStore.preferencesBoxName),
  ),
);
