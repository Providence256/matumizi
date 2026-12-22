import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Menu rows in one rounded box, separated by thin lines; [title] above it.
class MenuGroup extends StatelessWidget {
  const MenuGroup({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final outline = palette.cardBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(title!, style: context.textStyles.groupLabel),
          ),
        OutlinedSurface(
          color: palette.card,
          radius: context.shapes.card,
          side: BorderSide(color: outline),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 66, color: outline),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
