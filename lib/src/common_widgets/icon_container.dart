import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class IconContainer extends StatelessWidget {
  const IconContainer({
    super.key,
    required this.icon,
    required this.bgColor,
    this.width = 25,
    this.height = 25,
    this.iconSize = 14,
  });

  final IconData icon;
  final Color bgColor;
  final double width;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
      child: Icon(icon, size: iconSize, color: context.palette.onAccent),
    );
  }
}
