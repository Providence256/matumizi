import 'package:flutter/material.dart';
import 'package:matumizi/src/common_widgets/ui_id.dart';
import 'package:matumizi/src/constants/ui_ids.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Shown over the app at launch, whole from its first frame: the native
/// launch screen is only its background colour (see
/// flutter_native_splash.yaml). It fades out onto [child], which starts
/// behind it.
class WelcomeSplash extends StatefulWidget {
  const WelcomeSplash({super.key, required this.child});

  final Widget child;

  /// Long enough to read the texts (about 2.8 seconds), then the fade.
  static const duration = Duration(milliseconds: 3200);

  @override
  State<WelcomeSplash> createState() => _WelcomeSplashState();
}

class _WelcomeSplashState extends State<WelcomeSplash>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: WelcomeSplash.duration,
  );
  bool _done = false;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // The native launch screen stays (see main.dart) until the logo is
    // decoded, so the welcome screen shows up complete.
    precacheImage(const AssetImage(AppAssets.appLogo), context).whenComplete(
      () {
        FlutterNativeSplash.remove();
        if (!mounted) return;
        _controller.forward().whenComplete(() {
          if (mounted) setState(() => _done = true);
        });
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_done)
          // UI tests wait for it to go before looking at the app.
          UiId(
            UiIds.welcomeSplash,
            child: FadeTransition(
              opacity: ReverseAnimation(
                CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(0.87, 1, curve: Curves.easeOut),
                ),
              ),
              child: WelcomeView(progress: _controller),
            ),
          ),
      ],
    );
  }
}

/// The welcome screen itself: logo in the middle, texts under it, three
/// dots at the bottom. [progress] runs from 0 to 1 over the whole screen
/// and drives the dots.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key, required this.progress});

  final Animation<double> progress;

  static const logoSize = 128.0;

  @override
  Widget build(BuildContext context) {
    // The app's theme (light, dark or the phone's), like the rest of the app.
    final palette = context.palette;
    final styles = context.textStyles;
    // The native launch screen follows the phone (iOS, Android before 12).
    // When the app's theme differs, the welcome screen starts in the native
    // colour and blends into its own, instead of a sudden change.
    final native = AppPalette.forBrightness(
      MediaQuery.platformBrightnessOf(context),
    ).splashBackground;
    final blend = native == palette.splashBackground
        ? null
        : CurvedAnimation(
            parent: progress,
            curve: const Interval(0, 0.12, curve: Curves.easeOut),
          );

    final content = LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Center(
            child: Image.asset(
              AppAssets.appLogo,
              width: logoSize,
              height: logoSize,
              semanticLabel: context.l10n.appTitle,
            ),
          ),
          Positioned(
            left: 32,
            right: 32,
            top: constraints.maxHeight / 2 + logoSize / 2 + 20,
            child: WelcomeTexts(styles: styles),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 48,
            child: LoadingDots(progress: progress, palette: palette),
          ),
        ],
      ),
    );

    if (blend == null) {
      return Material(color: palette.splashBackground, child: content);
    }
    return AnimatedBuilder(
      animation: blend,
      builder: (context, child) => Material(
        color: Color.lerp(native, palette.splashBackground, blend.value),
        child: Opacity(opacity: blend.value, child: child),
      ),
      child: content,
    );
  }
}

/// The name, what the app is, and what it does for you.
class WelcomeTexts extends StatelessWidget {
  const WelcomeTexts({super.key, required this.styles});

  final AppTextStyles styles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.appTitle.toLowerCase(), style: styles.splashWordmark),
        const SizedBox(height: 6),
        Text(
          l10n.splashTagline,
          textAlign: TextAlign.center,
          style: styles.splashTagline,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.splashMessage,
          textAlign: TextAlign.center,
          maxLines: 3,
          style: styles.splashMessage,
        ),
      ],
    );
  }
}

/// Three dots (orange, purple, purple) that light up in turn.
class LoadingDots extends StatelessWidget {
  const LoadingDots({super.key, required this.progress, required this.palette});

  final Animation<double> progress;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final colors = [palette.accent, palette.brand, palette.brand];
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          for (var i = 0; i < colors.length; i++)
            Opacity(
              opacity: _opacity(i),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors[i],
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 8),
              ),
            ),
        ],
      ),
    );
  }

  /// A wave runs five times along the dots while the screen shows: dot [i]
  /// is brightest when the wave is on it.
  double _opacity(int i) {
    final wave = (progress.value * 5 - i / 3) % 1;
    final distance = (wave - 0.5).abs() * 2; // 0 on the dot, 1 far from it
    return 0.3 + 0.7 * (1 - distance);
  }
}
