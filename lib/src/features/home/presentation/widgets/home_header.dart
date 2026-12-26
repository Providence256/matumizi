import 'package:matumizi/src/routing/app_layout.dart';
import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/profile/presentation/profile_photo_controller.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/user_avatar.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// "Bonjour, Jean", today's date, the user's photo (to the profile) and the
/// reminders bell.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user =
        ref.watch(currentUserProvider).value ??
        ref.read(authRepositoryProvider).currentUser;
    final firstName = user?.name.trim().split(RegExp(r'\s+')).first ?? '';
    final today = DateFormat.MMMMEEEEd().format(clock.now());
    String? photo;
    if (user != null) {
      ref.watch(profilePhotoProvider(user.uid));
      photo = ref.read(profilePhotoProvider(user.uid).notifier).absolutePath;
    }

    return Row(
      spacing: 12,
      children: [
        if (user != null)
          Semantics(
            button: true,
            label: l10n.profileTitle,
            child: GestureDetector(
              onTap: () => context.go('/profile'),
              child: UserAvatar(user: user, localPhotoPath: photo, size: 48),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Two lines with large text, rather than "Bonjour, A…".
              WordSafeText(
                firstName.isEmpty ? l10n.hello : l10n.helloName(firstName),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
              Text(
                // "jeudi 23 octobre" -> "Jeudi 23 octobre".
                today.isEmpty
                    ? today
                    : today[0].toUpperCase() + today.substring(1),
                style: theme.textTheme.titleSmall!.copyWith(
                  color: context.palette.neutral,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: l10n.remindersTitle,
          onPressed: () => context.openDetail(AppRoute.reminders.name),
          icon: const Icon(Iconsax.notification),
        ),
      ],
    );
  }
}
