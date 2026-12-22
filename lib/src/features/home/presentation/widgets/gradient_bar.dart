import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:matumizi/src/features/home/presentation/widgets/dashboard_card.dart';

/// A track filling up to [value] (0..1) with the brand gradient, purple
/// into orange.
class GradientBar extends StatelessWidget {
  const GradientBar({super.key, required this.value});

  final double value;

  static const _height = 10.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: dashboardTrackColor(context),
        borderRadius: BorderRadius.circular(_height),
      ),
      alignment: Alignment.centerLeft,
      child: AnimatedValue(
        value: value.clamp(0.0, 1.0),
        builder: (context, shown) => FractionallySizedBox(
          widthFactor: shown,
          heightFactor: 1,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_height),
              gradient: LinearGradient(
                colors: [context.palette.brand, context.palette.accent],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
