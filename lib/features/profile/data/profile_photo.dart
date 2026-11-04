import 'package:expense_tracker/core/storage/attachment_storage.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';

/// The profile photo the user uploaded, kept on the device (one per
/// account). Its relative path is stored in the `preferences` box.
class ProfilePhotoController extends StateNotifier<String?> {
  ProfilePhotoController({
    required this.uid,
    required Box<String> preferences,
    required AttachmentStorage storage,
  }) : _preferences = preferences,
       _storage = storage,
       super(preferences.get(keyFor(uid)));

  static const folder = 'profile';

  static String keyFor(String uid) => 'profilePhoto:$uid';

  final String uid;
  final Box<String> _preferences;
  final AttachmentStorage _storage;

  bool get hasPhoto => state != null;

  /// Absolute path of the photo, or null if the user has none.
  String? get absolutePath => state == null ? null : _storage.resolve(state!);

  /// Copies [sourcePath] as the new photo and deletes the previous one.
  /// Each photo gets a new file name, so the old image isn't served from
  /// Flutter's image cache.
  Future<void> setPhoto(String sourcePath) async {
    final previous = state;
    final stored = await _storage.import(sourcePath, folder: folder);
    await _preferences.put(keyFor(uid), stored);
    state = stored;
    if (previous != null) await _storage.delete(previous);
  }

  Future<void> removePhoto() async {
    final previous = state;
    if (previous == null) return;
    await _preferences.delete(keyFor(uid));
    state = null;
    await _storage.delete(previous);
  }
}

/// Keyed by the user's uid, so each account on the device has its own photo.
final profilePhotoProvider = StateNotifierProvider.autoDispose
    .family<ProfilePhotoController, String?, String>(
      (ref, uid) => ProfilePhotoController(
        uid: uid,
        preferences: Hive.box<String>(HiveDataStore.preferencesBoxName),
        storage: ref.watch(attachmentStorageProvider),
      ),
    );
