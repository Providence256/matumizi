import 'package:matumizi/src/features/profile/presentation/widgets/user_avatar.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';

/// The user's photo in a ring of the brand colours, with a camera badge:
/// tap it to change the photo.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({
    super.key,
    required this.user,
    required this.localPhotoPath,
    required this.onTap,
  });

  final AppUser user;
  final String? localPhotoPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Semantics(
      button: true,
      label: context.l10n.changePhoto,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // A ring in the brand colours around the photo.
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [context.palette.brand, context.palette.accent],
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.scaffoldBackgroundColor,
                ),
                child: UserAvatar(
                  user: user,
                  localPhotoPath: localPhotoPath,
                  size: 96,
                ),
              ),
            ),
            Positioned(
              bottom: 2,
              right: 2,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.scaffoldBackgroundColor,
                    width: 3,
                  ),
                ),
                child: Icon(
                  Iconsax.camera,
                  color: context.palette.onAccent,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
