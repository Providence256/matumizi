import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    this.isLoading = false,
    this.onPressed,
  });

  final String text;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        child: isLoading
            ? Container(
                height: 20,
                width: 20,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: const CircularProgressIndicator(),
              )
            : Text(text, style: context.textStyles.buttonLabel),
      ),
    );
  }
}
