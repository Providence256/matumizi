import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

Color dashboardTrackColor(BuildContext context) => context.palette.track;

TextStyle dashboardTitleStyle(ThemeData theme) =>
    theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700);

TextStyle dashboardMutedStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .labelLarge!
    .copyWith(fontWeight: FontWeight.normal, color: context.palette.textMuted);

/// Title, a sentence and "Create… →": a card with nothing to show yet.
class EmptyCardContent extends StatelessWidget {
  const EmptyCardContent({
    super.key,
    required this.title,
    required this.text,
    required this.action,
  });

  final String title;
  final String text;
  final String action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(title, style: dashboardTitleStyle(theme)),
        Text(text, style: dashboardMutedStyle(context)),
        const SizedBox(height: 4),
        Row(
          spacing: 4,
          children: [
            Flexible(
              child: Text(
                action,
                style: theme.textTheme.labelLarge!.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Iconsax.arrow_right_3, size: 16, color: color),
          ],
        ),
      ],
    );
  }
}

/// A white card with a soft shadow (a raised surface in dark mode).
class DashboardCard extends StatelessWidget {
  const DashboardCard({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  static const _radius = 24.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final border = palette.dashboardBorder;
    return PressableScale(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          border: border == null ? null : Border.all(color: border),
          boxShadow: palette.dashboardShadow,
        ),
        child: Material(
          color: palette.card,
          borderRadius: BorderRadius.circular(_radius),
          child: InkWell(
            borderRadius: BorderRadius.circular(_radius),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
