import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

class LanguageRow extends StatelessWidget {
  const LanguageRow({
    super.key,
    required this.badge,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget badge;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: 14,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? primary : primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: selected ? context.palette.onAccent : primary,
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: selected ? context.palette.onAccent : primary,
                    ),
                    child: badge,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge!.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              AnimatedScale(
                scale: selected ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Icon(Iconsax.tick_circle5, color: primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
