import 'dart:io';

import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// Placeholder for a photo whose file is not on this phone (attachments
/// stay on the phone that added them).
class MissingPhoto extends StatelessWidget {
  const MissingPhoto({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // [dark]: in the photo viewer, black whatever the theme.
    final color = dark ? palette.onMediaMuted : palette.neutral;
    return Container(
      color: dark ? palette.media : palette.photoPlaceholder,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(Iconsax.gallery_slash, color: color),
          Text(
            context.l10n.photoMissing,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelSmall!.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// Full-screen photos: swipe between them, pinch or double-tap to zoom.
class PhotoViewer extends StatefulWidget {
  const PhotoViewer({super.key, required this.photos, this.initialIndex = 0});

  final List<String> photos;
  final int initialIndex;

  static Route<void> route({
    required List<String> photos,
    int initialIndex = 0,
  }) => PageRouteBuilder(
    opaque: false,
    barrierColor: AppPalette.light.media,
    pageBuilder: (_, _, _) =>
        PhotoViewer(photos: photos, initialIndex: initialIndex),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  /// Zoomed in: swiping pans the photo instead of changing it.
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.palette.media,
      appBar: AppBar(
        backgroundColor: context.palette.media,
        foregroundColor: context.palette.onMedia,
        leading: IconButton(
          tooltip: l10n.close,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        title: widget.photos.length > 1
            ? Text(
                l10n.photoCounter(_index + 1, widget.photos.length),
                style: context.textStyles.mediaTitle,
              )
            : null,
      ),
      body: PageView.builder(
        controller: _pages,
        physics: _zoomed
            ? const NeverScrollableScrollPhysics()
            : const PageScrollPhysics(),
        itemCount: widget.photos.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) => _ZoomablePhoto(
          path: widget.photos[i],
          onZoomChanged: (zoomed) => setState(() => _zoomed = zoomed),
        ),
      ),
    );
  }
}

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({required this.path, required this.onZoomChanged});

  final String path;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _transform = TransformationController();
  TapDownDetails? _doubleTap;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom(Matrix4 value) {
    _transform.value = value;
    widget.onZoomChanged(value.getMaxScaleOnAxis() > 1.01);
  }

  /// Double tap: 2.5x around the finger, or back to the whole photo.
  void _toggleZoom() {
    if (_transform.value.getMaxScaleOnAxis() > 1.01) {
      _zoom(Matrix4.identity());
      return;
    }
    final position = _doubleTap?.localPosition ?? Offset.zero;
    const scale = 2.5;
    _zoom(
      Matrix4.identity()
        ..translateByDouble(
          -position.dx * (scale - 1),
          -position.dy * (scale - 1),
          0,
          1,
        )
        ..scaleByDouble(scale, scale, 1, 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTap = details,
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        transformationController: _transform,
        minScale: 1,
        maxScale: 5,
        onInteractionEnd: (_) =>
            widget.onZoomChanged(_transform.value.getMaxScaleOnAxis() > 1.01),
        child: Center(
          child: Hero(
            tag: widget.path,
            child: File(widget.path).existsSync()
                ? Image.file(
                    File(widget.path),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const MissingPhoto(dark: true),
                  )
                : const MissingPhoto(dark: true),
          ),
        ),
      ),
    );
  }
}
