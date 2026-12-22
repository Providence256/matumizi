import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_controller.dart';
import 'package:matumizi/src/features/profile/presentation/profile_photo_controller.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/profile_avatar_button.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/email_chip.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/profile_photo_picker.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/edit_name_dialog.dart';

/// Photo, name and email of the signed-in user. Tap the photo to change it,
/// tap the name to edit it.
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user =
        ref.watch(currentUserProvider).value ??
        ref.read(authRepositoryProvider).currentUser;
    if (user == null) return const SizedBox(height: 180);

    // Watched so the avatar updates when the photo changes.
    ref.watch(profilePhotoProvider(user.uid));
    final photo = ref.read(profilePhotoProvider(user.uid).notifier);
    final theme = Theme.of(context);

    final primary = theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      // Same box as the menu groups below.
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.cardBorder),
      ),
      child: Column(
        spacing: 6,
        children: [
          ProfileAvatarButton(
            user: user,
            localPhotoPath: photo.absolutePath,
            onTap: () => changeProfilePhoto(context, photo),
          ),
          const SizedBox(height: 6),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _editName(context, ref, user.name),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(
                      user.name,
                      style: theme.textTheme.headlineSmall!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Iconsax.edit_2, size: 16, color: primary),
                ],
              ),
            ),
          ),
          if (user.email != null) EmailChip(email: user.email!),
        ],
      ),
    );
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final l10n = context.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => EditNameDialog(initialName: current),
    );
    if (name == null || name == current) return;

    final saved = await ref
        .read(authControllerProvider.notifier)
        .updateName(name);
    if (saved) {
      _toast(l10n.nameUpdated, ToastificationType.success);
    } else {
      final error = ref.read(authControllerProvider).error;
      _toast(errorMessage(error ?? '', l10n), ToastificationType.error);
    }
  }

  void _toast(String message, ToastificationType type) {
    toastification.show(
      type: type,
      style: ToastificationStyle.fillColored,
      title: Text(message),
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.bottomRight,
    );
  }
}
