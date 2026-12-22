import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Continue with Google, continue with Apple. A button without an action
/// is not shown: Apple comes with the Apple Developer Program (plan, 3.1).
class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({super.key, this.onGoogle, this.onApple});

  final VoidCallback? onGoogle;
  final VoidCallback? onApple;

  @override
  Widget build(BuildContext context) {
    final appleBackground = context.palette.appleButton;
    final appleForeground = context.palette.onAppleButton;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: onGoogle,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            icon: Image.asset(
              AppAssets.googleLogo,
              height: 20,
              width: 20,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.g_mobiledata, size: 32);
              },
            ),
            label: Text(
              context.l10n.continueWithGoogle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),

        if (onApple != null) ...[
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: onApple,
              // Apple's style: black button in light mode, white in dark
              // mode (the label was black on black there).
              style: OutlinedButton.styleFrom(
                backgroundColor: appleBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: appleBackground),
              ),
              icon: Icon(Icons.apple, color: appleForeground, size: 28),
              label: Text(
                context.l10n.continueWithApple,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge!.copyWith(color: appleForeground),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
