import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: context.textStyles.sectionLabel);
  }
}
