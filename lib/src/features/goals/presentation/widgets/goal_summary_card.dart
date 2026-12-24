import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/goals/presentation/widgets/goal_card.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// The ring, the amounts and the goal's status, on a wash of its colour.
class GoalSummaryCard extends StatelessWidget {
  const GoalSummaryCard({
    super.key,
    required this.progress,
    required this.color,
  });

  final GoalProgress progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final goal = progress.goal;
    final now = clock.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            context.palette.tint(color, Tint.gradient),
            context.palette.tint(color, Tint.faint),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        spacing: 4,
        children: [
          SizedBox.square(
            dimension: 150,
            // The ring fills and the percentage counts up together.
            child: AnimatedValue(
              value: progress.ratio,
              builder: (context, ratio) => Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 12,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                    strokeCap: StrokeCap.round,
                  ),
                  Center(
                    child: Text(
                      formatPercent(ratio * 100),
                      style: theme.textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              MoneyFormat.format(progress.saved, goal.currency),
              style: theme.textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            l10n.budgetOfAmount(MoneyFormat.format(goal.target, goal.currency)),
            style: context.textStyles.itemMutedLarge,
          ),
          const SizedBox(height: 8),
          ItemPill(text: goalStatus(progress, l10n, now), color: color),
        ],
      ),
    );
  }
}
