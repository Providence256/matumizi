import 'package:matumizi/src/common_widgets/dialog_actions.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:go_router/go_router.dart';

class CustomAlertDialog extends StatelessWidget {
  const CustomAlertDialog({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.actionTitle,
    required this.onPressed,
  });
  final String title;
  final String subTitle;
  final IconData icon;
  final String actionTitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.shapes.card),
      ),
      // Scrolls rather than overflowing with a large text setting.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 10,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.palette.dangerBadge,
                borderRadius: BorderRadius.circular(context.shapes.badge),
              ),
              child: Icon(icon, color: context.palette.danger, size: 20),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.dialogTitle,
            ),
            Text(
              subTitle,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            DialogActions(
              cancelLabel: context.l10n.cancel,
              onCancel: () => context.pop(false),
              confirmLabel: actionTitle,
              onConfirm: onPressed,
            ),
          ],
        ),
      ),
    );
  }
}
