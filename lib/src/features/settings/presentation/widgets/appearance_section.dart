import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:flutter/material.dart';

class AppearanceSectionTitle extends StatelessWidget {
  const AppearanceSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

/// Rows in one rounded box, separated by thin lines (iOS-style group).
class AppearanceGroup extends StatelessWidget {
  const AppearanceGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fields = theme.inputDecorationTheme;
    final outline =
        fields.enabledBorder?.borderSide.color ?? theme.colorScheme.outline;

    return OutlinedSurface(
      color: fields.fillColor ?? theme.colorScheme.surface,
      radius: 18,
      side: BorderSide(color: outline),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 64, color: outline),
            children[i],
          ],
        ],
      ),
    );
  }
}
