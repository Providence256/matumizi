import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// A tab's main screen (Home, Wallet, Profile), first in the tab's
/// navigator. In two columns the tabs' scaffold shows it on the left, and
/// the navigator is the right column: there, an empty page stands in.
class BranchRoot extends StatelessWidget {
  const BranchRoot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      AppLayout.of(context) == AppLayout.expanded
      ? const EmptyDetailPane()
      : child;
}

/// The right column before a screen is opened from the left one.
class EmptyDetailPane extends StatelessWidget {
  const EmptyDetailPane({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = context.palette.textMuted;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Icon(Iconsax.mouse_circle, size: 48, color: muted),
              Text(
                context.l10n.emptyDetailPane,
                textAlign: TextAlign.center,
                style: context.textStyles.itemMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
