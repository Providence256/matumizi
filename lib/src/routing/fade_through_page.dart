import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Onboarding, sign-in, loading, setup and the app replace one another
/// (go, not push), which showed as a cut. They fade through instead: the old
/// screen first disappears behind the background colour, then the new one
/// appears, growing slightly into place (no two screens mixed halfway).
Page<void> fadeThroughPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 500),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (reduceMotion(context)) return child;
      final cover = CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.35, curve: Curves.easeOut),
      );
      final content = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
      );
      return Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: cover,
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
          ),
          FadeTransition(
            opacity: content,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(content),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}
