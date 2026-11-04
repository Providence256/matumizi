import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:flutter/material.dart';

/// The bottom tabs, each kept alive (scroll position, open screens), with a
/// short cross-fade when switching instead of a cut.
class AnimatedBranchContainer extends StatelessWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Stack(
      children: [
        for (var i = 0; i < children.length; i++)
          _Branch(
            visible: i == currentIndex,
            duration: duration,
            child: children[i],
          ),
      ],
    );
  }
}

class _Branch extends StatefulWidget {
  const _Branch({
    required this.visible,
    required this.duration,
    required this.child,
  });

  final bool visible;
  final Duration duration;
  final Widget child;

  @override
  State<_Branch> createState() => _BranchState();
}

class _BranchState extends State<_Branch> {
  /// Still on screen: visible, or fading out.
  late bool _shown = widget.visible;

  @override
  void didUpdateWidget(_Branch old) {
    super.didUpdateWidget(old);
    if (widget.visible) _shown = true;
  }

  @override
  Widget build(BuildContext context) {
    // The fade runs outside the TickerMode: a hidden tab's animations are
    // paused, but its fade-out must finish, or the old tab stayed on top of
    // the new one (taps went to the tab below, the screen showed the old).
    return AnimatedOpacity(
      opacity: widget.visible ? 1 : 0,
      duration: widget.duration,
      curve: Curves.easeOut,
      onEnd: () {
        // With no animation (duration zero) this runs during the build:
        // that case is already covered by the offstage test below.
        if (widget.duration == Duration.zero) return;
        if (!widget.visible && mounted) setState(() => _shown = false);
      },
      // Faded out: not painted, not hit, not read, its animations paused;
      // kept in the tree so its screens and scroll position survive.
      child: Offstage(
        offstage:
            !widget.visible && (!_shown || widget.duration == Duration.zero),
        child: IgnorePointer(
          ignoring: !widget.visible,
          child: ExcludeFocus(
            excluding: !widget.visible,
            child: ExcludeSemantics(
              excluding: !widget.visible,
              child: TickerMode(enabled: widget.visible, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
