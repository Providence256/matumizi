import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/features/authentication/data/auth_repository.dart';
import 'package:expense_tracker/features/authentication/presentation/auth_controller.dart';
import 'package:expense_tracker/features/profile/data/profile_photo.dart';
import 'package:expense_tracker/features/profile/presentation/widgets/menu_title.dart';
import 'package:expense_tracker/features/profile/presentation/widgets/user_avatar.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toastification/toastification.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authControllerProvider);
    return Scaffold(
      body: SafeArea(
        // Scrolls on small phones: the header plus six entries don't fit.
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            children: [
              SizedBox(height: 40),
              const _ProfileHeader(),
              const SizedBox(height: 40),
              // Menu Items
              SizedBox(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    spacing: 10,
                    children: [
                      MenuTile(
                        icon: Icons.attach_money,
                        iconColor: Colors.purple.shade400,
                        title: context.l10n.accountsTitle,
                        onTap: () => context.pushNamed(AppRoute.accounts.name),
                      ),
                      MenuTile(
                        icon: Iconsax.receipt_2,
                        iconColor: Colors.pink.shade400,
                        title: context.l10n.subscriptionsTitle,
                        onTap: () =>
                            context.pushNamed(AppRoute.subscriptions.name),
                      ),
                      MenuTile(
                        icon: Iconsax.people,
                        iconColor: Colors.orange.shade700,
                        title: context.l10n.debtsTitle,
                        onTap: () => context.pushNamed(AppRoute.debts.name),
                      ),
                      MenuTile(
                        icon: Iconsax.repeat,
                        iconColor: Colors.deepPurple.shade400,
                        title: context.l10n.recurringTitle,
                        onTap: () => context.pushNamed(AppRoute.recurring.name),
                      ),
                      MenuTile(
                        icon: Icons.category,
                        iconColor: Colors.green.shade400,
                        title: context.l10n.categoriesTitle,
                        onTap: () =>
                            context.pushNamed(AppRoute.categories.name),
                      ),
                      MenuTile(
                        icon: Icons.notifications,
                        iconColor: Colors.blue.shade700,
                        title: context.l10n.remindersTitle,
                        onTap: () => context.pushNamed(AppRoute.reminders.name),
                      ),
                      MenuTile(
                        icon: Icons.settings,
                        iconColor: Colors.teal.shade600,
                        title: context.l10n.settingsTitle,
                        onTap: () => context.pushNamed(AppRoute.settings.name),
                      ),
                      MenuTile(
                        icon: Iconsax.logout,
                        iconColor: Colors.red.shade500,
                        title: context.l10n.logout,
                        onTap: state.isLoading
                            ? null
                            : () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => CustomAlertDialog(
                                    title: context.l10n.logoutTitle,
                                    subTitle: context.l10n.logoutConfirm,
                                    icon: Iconsax.logout,
                                    actionTitle: context.l10n.logout,
                                    onPressed: () => context.pop(true),
                                  ),
                                );

                                if (confirm == true) {
                                  final controller = ref.read(
                                    authControllerProvider.notifier,
                                  );
                                  await controller.signOut();
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Photo, name and email of the signed-in user. Tap the photo to change it,
/// tap the name to edit it.
class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader();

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

    return Column(
      spacing: 6,
      children: [
        Semantics(
          button: true,
          label: context.l10n.changePhoto,
          child: GestureDetector(
            onTap: () => _showPhotoOptions(context, ref, photo),
            child: Stack(
              children: [
                UserAvatar(user: user, localPhotoPath: photo.absolutePath),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.scaffoldBackgroundColor,
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Iconsax.camera,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          borderRadius: BorderRadius.circular(8),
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
                    style: theme.textTheme.headlineSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Iconsax.edit_2, size: 16, color: Colors.grey.shade500),
              ],
            ),
          ),
        ),
        if (user.email != null)
          Text(
            user.email!,
            style: theme.textTheme.titleSmall!.copyWith(color: Colors.grey),
          ),
      ],
    );
  }

  Future<void> _showPhotoOptions(
    BuildContext context,
    WidgetRef ref,
    ProfilePhotoController photo,
  ) async {
    final l10n = context.l10n;
    final hasPhoto = photo.hasPhoto;

    final choice = await showModalBottomSheet<_PhotoAction>(
      context: context,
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
                leading: const Icon(Iconsax.trash, color: Colors.red),
                title: Text(
                  l10n.removePhoto,
                  style: const TextStyle(color: Colors.red),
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
        _toast(l10n.photoRemoved, ToastificationType.success);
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
      _toast(l10n.photoUpdated, ToastificationType.success);
    } catch (e) {
      _toast(errorMessage(e, l10n), ToastificationType.error);
    }
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final l10n = context.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _EditNameDialog(initialName: current),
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

enum _PhotoAction { camera, gallery, remove }

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.editName),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: l10n.fullName),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? l10n.enterNameError : null,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
