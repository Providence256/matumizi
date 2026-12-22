import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// The app sketched in light or dark: a header, the purple balance card and
/// two rows. "System" shows both, cut diagonally.
class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final preview = switch (mode) {
      ThemeMode.light => const _MiniApp(dark: false),
      ThemeMode.dark => const _MiniApp(dark: true),
      ThemeMode.system => Stack(
        fit: StackFit.expand,
        children: [
          const _MiniApp(dark: false),
          ClipPath(
            clipper: _DiagonalClipper(),
            child: const _MiniApp(dark: true),
          ),
        ],
      ),
    };
    // A thin outline: the dark sketch stays visible on the dark page.
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.miniOutline),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(14), child: preview),
    );
  }
}

class _MiniApp extends StatelessWidget {
  const _MiniApp({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    // The mode pictured, whatever the app's current one.
    final palette = dark ? AppPalette.dark : AppPalette.light;
    final background = palette.miniBackground;
    final surface = palette.card;
    final line = palette.miniLine;

    Widget bar(double width, {double height = 5}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: line,
        borderRadius: BorderRadius.circular(3),
      ),
    );

    return ColoredBox(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Row(
              spacing: 4,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: line,
                    shape: BoxShape.circle,
                  ),
                ),
                bar(22),
              ],
            ),
            // The balance card.
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: palette.brand,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Container(
                      width: 18,
                      height: 3,
                      color: palette.onAccent.withValues(alpha: 0.6),
                    ),
                    Container(width: 30, height: 6, color: palette.onAccent),
                  ],
                ),
              ),
            ),
            for (final accent in [palette.accent, palette.miniIncome])
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    spacing: 4,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(child: bar(double.infinity, height: 4)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The bottom-right half, below the diagonal.
class _DiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_DiagonalClipper oldClipper) => false;
}
