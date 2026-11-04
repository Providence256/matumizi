import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CenteredSvgIcon extends StatelessWidget {
  const CenteredSvgIcon({
    super.key,
    required this.iconName,
    required this.color,
    this.icon,
  });

  final String iconName;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isSvg = iconName.endsWith('.svg');
    return FractionallySizedBox(
      widthFactor: 0.5,
      heightFactor: 0.5,
      child: isSvg
          ? SvgPicture.asset(
              iconName,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            )
          : FittedBox(child: Icon(icon, color: color)),
    );
  }
}
