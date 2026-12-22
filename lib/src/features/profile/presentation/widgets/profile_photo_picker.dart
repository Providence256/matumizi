import 'package:matumizi/src/features/profile/presentation/profile_photo_controller.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toastification/toastification.dart';

enum _PhotoAction { camera, gallery, remove }

/// Take a photo, pick one or remove the current one, then save the choice.
Future<void> changeProfilePhoto(
  BuildContext context,
  ProfilePhotoController photo,
) async {
  final l10n = context.l10n;
  final hasPhoto = photo.hasPhoto;

  final choice = await showModalBottomSheet<_PhotoAction>(
    context: context,
    // In front of the bottom navigation bar, not inside the tab.
    useRootNavigator: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Iconsax.camera),
            title: Text(l10n.takePhoto),
            onTap: () => Navigator.of(context).pop(_PhotoAction.camera),
          ),
          ListTile(
            leading: const Icon(Iconsax.gallery),
            title: Text(l10n.chooseFromGallery),
            onTap: () => Navigator.of(context).pop(_PhotoAction.gallery),
          ),
          if (hasPhoto)
            ListTile(
              leading: Icon(Iconsax.trash, color: context.palette.danger),
              title: Text(
                l10n.removePhoto,
                style: TextStyle(color: context.palette.danger),
              ),
              onTap: () => Navigator.of(context).pop(_PhotoAction.remove),
            ),
        ],
      ),
    ),
  );
  if (choice == null) return;

  try {
    if (choice == _PhotoAction.remove) {
      await photo.removePhoto();
      _photoToast(l10n.photoRemoved, ToastificationType.success);
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: choice == _PhotoAction.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      // An avatar never needs more: keeps the copy small.
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return;

    await photo.setPhoto(picked.path);
    _photoToast(l10n.photoUpdated, ToastificationType.success);
  } catch (e) {
    _photoToast(errorMessage(e, l10n), ToastificationType.error);
  }
}

void _photoToast(String message, ToastificationType type) {
  toastification.show(
    type: type,
    style: ToastificationStyle.fillColored,
    title: Text(message),
    autoCloseDuration: const Duration(seconds: 3),
    alignment: Alignment.bottomRight,
  );
}
