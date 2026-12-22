import 'package:flutter/material.dart';
import 'package:matumizi/src/constants/app_assets.dart';

/// The app's logo, as on the home screen icon.
class AppLogoBadge extends StatelessWidget {
  const AppLogoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.appLogo,
      width: 72,
      height: 72,
      semanticLabel: 'Matumizi',
    );
  }
}
