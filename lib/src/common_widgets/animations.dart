import 'package:flutter/material.dart';

/// The system asks for fewer animations (accessibility setting): every
/// widget below then shows its final state at once.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Fades and slides [child] up into place when it first appears. In a list,
/// [index] staggers the rows; rows past the first screen appear at once, so
/// scrolling back up doesn't replay a cascade.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 24,
  });

  final Widget child;
  final int index;

  /// How far below its place it starts, in pixels.
  final double offset;

  static const _staggered = 10;
  static const _step = Duration(milliseconds: 45);
  static const _duration = Duration(milliseconds: 420);

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  // The delay is part of the animation (an Interval), not a timer: nothing
  // is left pending when the screen closes early.
  late final int _delayMs =
      FadeSlideIn._step.inMilliseconds *
      widget.index.clamp(0, FadeSlideIn._staggered);
  late final _controller = AnimationController(
    vsync: this,
    duration: FadeSlideIn._duration + Duration(milliseconds: _delayMs),
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _delayMs / _controller.duration!.inMilliseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context) || widget.index >= FadeSlideIn._staggered) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, widget.offset * (1 - _curve.value)),
          child: child,
        ),
      ),
    );
  }
}

/// A money amount that counts up to [value] the first time, then rolls
/// from the old value to the new one when it changes.
class AnimatedAmount extends StatelessWidget {
  const AnimatedAmount({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.textAlign,
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) {
      return Text(format(value), style: style, textAlign: textAlign);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => Text(
        // The exact amount at the end, not a rounding of the animation.
        format(shown == value ? value : shown),
        style: style,
        textAlign: textAlign,
        // Screen readers read the real amount, not each step.
        semanticsLabel: format(value),
      ),
    );
  }
}

/// A progress bar that fills up to [value] (0..1) instead of appearing full.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.backgroundColor,
    this.minHeight = 8,
    this.radius = 8,
  });

  final double value;
  final Color color;
  final Color? backgroundColor;
  final double minHeight;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget bar(double shown) => ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LinearProgressIndicator(
        value: shown,
        minHeight: minHeight,
        color: color,
        backgroundColor: backgroundColor ?? color.withValues(alpha: 0.15),
      ),
    );
    if (reduceMotion(context)) return bar(value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => bar(shown),
    );
  }
}

/// Animates a number from 0 (first time) or its previous value to [value],
/// for widgets that draw it themselves (rings, charts).
class AnimatedValue extends StatelessWidget {
  const AnimatedValue({
    super.key,
    required this.value,
    required this.builder,
    this.duration = const Duration(milliseconds: 900),
  });

  final double value;
  final Widget Function(BuildContext context, double value) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return builder(context, value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => builder(context, shown),
    );
  }
}

/// Shrinks a little while pressed: cards and buttons feel physical.
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.scale = 0.97});

  final Widget child;
  final double scale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    // The finger can lift after the widget is gone: a list item scrolled
    // away by a fling, or a screen closed by the tap itself.
    if (!mounted || _pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    // Listens without taking the tap: the child's own InkWell still gets it.
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion(context) ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Builds [builder] once with `grown: false`, then with `grown: true` on the
/// next frame: a chart drawn from zero, then with its values, lets the chart
/// library animate the bars rising.
class GrowIn extends StatefulWidget {
  const GrowIn({super.key, required this.builder});

  final Widget Function(BuildContext context, bool grown) builder;

  @override
  State<GrowIn> createState() => _GrowInState();
}

class _GrowInState extends State<GrowIn> {
  bool _grown = false;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    if (reduceMotion(context)) {
      _grown = true;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _grown = true);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _grown);
}
