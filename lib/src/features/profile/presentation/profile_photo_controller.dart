import 'package:matumizi/src/features/profile/data/profile_photo_repository.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_photo_controller.g.dart';

/// The profile photo the user uploaded, kept on the device (one per
/// account). The state is its relative path, or null.
///
/// Keyed by the user's uid, so each account on the device has its own photo.
@Riverpod(name: 'profilePhotoProvider')
class ProfilePhotoController extends _$ProfilePhotoController {
  @override
  String? build(String uid) =>
      ref.watch(profilePhotoRepositoryProvider).load(uid);

  AttachmentRepository get _storage => ref.read(attachmentRepositoryProvider);

  bool get hasPhoto => state != null;

  /// Absolute path of the photo, or null if the user has none.
  String? get absolutePath => state == null ? null : _storage.resolve(state!);

  /// Copies [sourcePath] as the new photo and deletes the previous one.
  /// Each photo gets a new file name, so the old image isn't served from
  /// Flutter's image cache.
  Future<void> setPhoto(String sourcePath) async {
    // Read before the first await: the screen may close meanwhile.
    final repository = ref.read(profilePhotoRepositoryProvider);
    final storage = _storage;
    final previous = state;
    final stored = await storage.import(
      sourcePath,
      folder: ProfilePhotoRepository.folder,
    );
    await repository.save(uid, stored);
    if (ref.mounted) state = stored;
    if (previous != null) await storage.delete(previous);
  }

  Future<void> removePhoto() async {
    final previous = state;
    if (previous == null) return;
    final storage = _storage;
    await ref.read(profilePhotoRepositoryProvider).delete(uid);
    if (ref.mounted) state = null;
    await storage.delete(previous);
  }
}
