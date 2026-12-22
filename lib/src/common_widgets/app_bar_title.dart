import 'package:flutter/material.dart';

/// A screen title that shrinks a little when it is too long ("Nouvelle
/// transaction" with a large text setting) instead of ending in "…".
class AppBarTitle extends StatelessWidget {
  const AppBarTitle(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(text, maxLines: 1, style: style),
    );
  }
}
