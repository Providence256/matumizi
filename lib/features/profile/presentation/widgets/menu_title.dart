import 'package:expense_tracker/common/widgets/title_widget.dart';
import 'package:flutter/material.dart';

class MenuTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback? onTap;

  /// Replaces the chevron, e.g. with a Switch.
  final Widget? trailing;

  const MenuTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
        child: Row(
          spacing: 16,
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            Expanded(child: TitleWidget(title: title)),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade400,
                  size: 24,
                ),
          ],
        ),
      ),
    );
  }
}
