import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Grey shapes with a light sweeping across them: the layout of what is
/// loading, instead of a spinner. Still (no sweep) when the system asks for
/// fewer animations.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.palette.skeletonBase;
    final highlight = context.palette.skeletonHighlight;

    return Semantics(
      // Read as "loading" rather than as empty shapes.
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          // -1 -> 2: the light band enters on the left and leaves on the right.
          final t = _controller.value * 3 - 1;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
              begin: Alignment(t - 1, -0.3),
              end: Alignment(t + 1, 0.3),
            ).createShader(bounds),
            child: child,
          );
        },
      ),
    );
  }
}

/// One shape. Only meant inside a [Shimmer], which paints it: its own
/// colour just has to be opaque.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        // Any opaque colour: the Shimmer paints over it.
        color: context.palette.skeletonBase,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// A transaction row: icon, two lines, amount.
class SkeletonTransactionTile extends StatelessWidget {
  const SkeletonTransactionTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 7, horizontal: 10),
      child: Row(
        spacing: 15,
        children: [
          SkeletonBox(width: 45, height: 45, radius: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                SkeletonBox(width: 120, height: 14),
                SkeletonBox(width: 80, height: 12),
              ],
            ),
          ),
          SkeletonBox(width: 70, height: 14),
        ],
      ),
    );
  }
}

/// A rounded card (budget, goal, debt, subscription…).
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.height = 96});

  final double height;

  @override
  Widget build(BuildContext context) =>
      SkeletonBox(height: height, radius: 16, width: double.infinity);
}

/// [count] rows of [item], for a list that is loading. Doesn't scroll by
/// itself: it can sit in a Column or a scroll view.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.count = 6,
    this.item = const SkeletonTransactionTile(),
    this.spacing = 10,
    this.padding = EdgeInsets.zero,
  });

  /// Rows of cards, e.g. budgets or goals.
  SkeletonList.cards({
    super.key,
    this.count = 4,
    double height = 96,
    this.spacing = 12,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 16),
  }) : item = SkeletonCard(height: height);

  final int count;
  final Widget item;
  final double spacing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // Never overflows a short space: the rows past the bottom are cut.
    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: spacing,
          children: [for (var i = 0; i < count; i++) item],
        ),
      ),
    );
  }
}

/// Category grid: icon squares with a label under each.
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({super.key, this.count = 12});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Wrap(
        spacing: 24,
        runSpacing: 20,
        alignment: WrapAlignment.spaceBetween,
        children: [
          for (var i = 0; i < count; i++)
            const Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                SkeletonBox(width: 55, height: 55, radius: 15),
                SkeletonBox(width: 50, height: 10),
              ],
            ),
        ],
      ),
    );
  }
}

/// A details screen: big circle, amount, a few lines.
class SkeletonDetails extends StatelessWidget {
  const SkeletonDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(24),
        child: Column(
          spacing: 16,
          children: [
            SkeletonBox(height: 120, circle: true),
            SkeletonBox(width: 160, height: 28),
            SkeletonBox(width: 120, height: 14),
            SizedBox(height: 8),
            SkeletonBox(width: double.infinity, height: 48, radius: 24),
            SkeletonBox(width: double.infinity, height: 48, radius: 24),
            SizedBox(height: 8),
            SkeletonTransactionTile(),
            SkeletonTransactionTile(),
          ],
        ),
      ),
    );
  }
}

/// The Overview screen: two totals, a chart and its legend.
class SkeletonOverview extends StatelessWidget {
  const SkeletonOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: Column(
        spacing: 20,
        children: [
          Row(
            spacing: 20,
            children: [
              Expanded(child: SkeletonBox(height: 90, radius: 15)),
              Expanded(child: SkeletonBox(height: 90, radius: 15)),
            ],
          ),
          SkeletonBox(width: double.infinity, height: 16),
          SkeletonBox(width: double.infinity, height: 220, radius: 16),
          SkeletonTransactionTile(),
          SkeletonTransactionTile(),
        ],
      ),
    );
  }
}

/// The Home screen while the user's data opens: balance card, then rows.
class SkeletonHome extends StatelessWidget {
  const SkeletonHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          SkeletonBox(width: 140, height: 28),
          SizedBox(height: 4),
          SkeletonBox(width: double.infinity, height: 190, radius: 30),
          SizedBox(height: 4),
          SkeletonBox(width: 120, height: 16),
          SkeletonTransactionTile(),
          SkeletonTransactionTile(),
          SkeletonTransactionTile(),
          SkeletonTransactionTile(),
        ],
      ),
    );
  }
}
