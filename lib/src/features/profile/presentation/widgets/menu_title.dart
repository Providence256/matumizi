import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// A row of a menu (Profile, Settings): a tinted badge with the icon in
/// [iconColor], the title, and a chevron (or [trailing]). Meant to sit in a
/// [MenuGroup].
class MenuTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;

  /// A muted line under the title, e.g. what a switch does.
  final String? subtitle;
  final VoidCallback? onTap;

  /// Replaces the chevron, e.g. with a Switch.
  final Widget? trailing;

  /// Red title, no chevron: logging out, deleting.
  final bool destructive;

  const MenuTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final muted = context.palette.textMuted;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.palette.tint(iconColor, Tint.badge),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            // A long title wraps instead of overflowing, e.g. next to a
            // Switch.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  WordSafeText(
                    title,
                    style: context.textStyles.menuLabel.copyWith(
                      color: destructive ? context.palette.expense : null,
                      fontWeight: destructive ? FontWeight.w600 : null,
                    ),
                  ),
                  if (subtitle case final subtitle?)
                    WordSafeText(subtitle, style: context.textStyles.itemMuted),
                ],
              ),
            ),
            trailing ??
                (destructive
                    ? const SizedBox.shrink()
                    : Icon(Iconsax.arrow_right_3, color: muted, size: 18)),
          ],
        ),
      ),
    );
  }
}
