import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:matumizi/src/features/home/presentation/widgets/dashboard_card.dart';

/// An orange arc on a light track, the percentage in its centre.
class GoalRing extends StatelessWidget {
  const GoalRing({super.key, required this.ratio});

  final double ratio;

  static const _size = 70.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedValue(
      value: ratio,
      builder: (context, shown) => SizedBox.square(
        dimension: _size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: shown,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: context.palette.accent,
              backgroundColor: dashboardTrackColor(context),
            ),
            Center(
              child: Text(
                '${(shown * 100).round()}%',
                style: dashboardTitleStyle(Theme.of(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
