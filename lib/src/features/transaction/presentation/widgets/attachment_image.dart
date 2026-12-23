import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/sync/application/attachment_sync.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/photo_viewer.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// A receipt photo, from its stored path. Taken on another phone, it is
/// downloaded the first time it is shown.
class AttachmentImage extends ConsumerWidget {
  const AttachmentImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.dark = false,
  });

  /// As stored in the transaction (`attachments/<id>.jpg`).
  final String path;
  final BoxFit fit;

  /// Decode smaller (thumbnails).
  final int? cacheWidth;

  /// In the photo viewer: black whatever the theme.
  final bool dark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = File(ref.watch(attachmentRepositoryProvider).resolve(path));
    Widget image() => Image.file(
      file,
      fit: fit,
      cacheWidth: cacheWidth,
      errorBuilder: (_, _, _) => MissingPhoto(dark: dark),
    );

    if (file.existsSync()) return image();
    return ref
        .watch(attachmentAvailableProvider(path))
        .when(
          data: (available) => available ? image() : MissingPhoto(dark: dark),
          loading: () => _LoadingPhoto(dark: dark),
          error: (_, _) => MissingPhoto(dark: dark),
        );
  }
}

class _LoadingPhoto extends StatelessWidget {
  const _LoadingPhoto({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      color: dark ? palette.media : palette.photoPlaceholder,
      alignment: Alignment.center,
      child: SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          semanticsLabel: context.l10n.photoLoading,
          color: dark ? palette.onMediaMuted : null,
        ),
      ),
    );
  }
}
