import 'dart:io';

import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// The user's picture: the photo uploaded on this device, else the one from
/// their Firebase profile, else their initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.localPhotoPath,
    this.size = 112,
  });

  final AppUser user;

  /// Absolute path of the photo uploaded in the app, if any.
  final String? localPhotoPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final localPhoto = localPhotoPath;
    final networkPhoto = user.photoUrl;

    final Widget image;
    if (localPhoto != null) {
      image = Image.file(
        File(localPhoto),
        fit: BoxFit.cover,
        // A deleted or unreadable file falls back to the initials.
        errorBuilder: (_, _, _) => _Initials(user: user, size: size),
      );
    } else if (networkPhoto != null && networkPhoto.isNotEmpty) {
      image = Image.network(
        networkPhoto,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _Initials(user: user, size: size),
      );
    } else {
      image = _Initials(user: user, size: size);
    }

    return SizedBox.square(
      dimension: size,
      child: ClipOval(child: image),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.user, required this.size});

  final AppUser user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = user.initials;
    return Container(
      color: scheme.primary.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: initials.isEmpty
          ? Icon(Icons.person, size: size * 0.45, color: scheme.primary)
          : Text(
              initials,
              style: context.textStyles.avatarInitials
                  .copyWith(color: scheme.primary)
                  .apply(fontSizeFactor: size * 0.36),
            ),
    );
  }
}
