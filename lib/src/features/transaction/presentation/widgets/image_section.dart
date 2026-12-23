import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/attachment_image.dart';

/// A receipt photo, made smaller first: plenty to read a receipt, and
/// light to send to the cloud (well under 1 MB).
Future<XFile?> pickReceiptPhoto(ImageSource source) => ImagePicker().pickImage(
  source: source,
  maxWidth: 1600,
  maxHeight: 1600,
  imageQuality: 80,
);

class ImagesSection extends StatelessWidget {
  const ImagesSection({
    super.key,
    required this.images,
    required this.onImageAdded,
    required this.onImageRemoved,
  });

  /// As stored in the transaction (see [AttachmentImage]).
  final List<String> images;
  final ValueChanged<String> onImageAdded;
  final ValueChanged<int> onImageRemoved;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          context.l10n.attachmentsOptional,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (images.isEmpty)
          AddImageButtons(onImageAdded: onImageAdded)
        else
          ImageGrid(
            images: images,
            onImageRemoved: onImageRemoved,
            onImageAdded: images.length < 3 ? onImageAdded : null,
          ),
      ],
    );
  }
}

class AddImageButtons extends StatelessWidget {
  const AddImageButtons({super.key, required this.onImageAdded});

  final ValueChanged<String> onImageAdded;

  Future<void> _pickImage(ImageSource source) async {
    final image = await pickReceiptPhoto(source);

    if (image != null) {
      onImageAdded(image.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickImage(ImageSource.camera),
            icon: const Icon(Iconsax.camera),
            // Shrinks rather than wrapping ("Appareil / photo").
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                context.l10n.camera,
                maxLines: 1,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickImage(ImageSource.gallery),
            icon: const Icon(Iconsax.gallery),
            // Shrinks rather than wrapping ("Appareil / photo").
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                context.l10n.gallery,
                maxLines: 1,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ImageGrid extends StatelessWidget {
  const ImageGrid({
    super.key,
    required this.images,
    required this.onImageRemoved,
    this.onImageAdded,
  });

  final List<String> images;
  final ValueChanged<int> onImageRemoved;
  final ValueChanged<String>? onImageAdded;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length + (onImageAdded != null ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < images.length) {
            return ImageThumbnail(
              imagePath: images[index],
              onRemove: () => onImageRemoved(index),
            );
          }

          return AddImageTile(
            onTap: () async {
              final image = await pickReceiptPhoto(ImageSource.gallery);
              if (image != null) {
                onImageAdded!(image.path);
              }
            },
          );
        },
      ),
    );
  }
}

class ImageThumbnail extends StatelessWidget {
  const ImageThumbnail({
    super.key,
    required this.imagePath,
    required this.onRemove,
  });
  final String imagePath;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 100,
              child: AttachmentImage(path: imagePath, cacheWidth: 300),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.palette.mediaScrim,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: context.palette.onAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddImageTile extends StatelessWidget {
  const AddImageTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: context.palette.tileFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 5,
          children: [
            Icon(Icons.add_a_photo_outlined, color: context.palette.neutral),
            Text(context.l10n.add, style: context.textStyles.tileLabel),
          ],
        ),
      ),
    );
  }
}
