import 'package:matumizi/src/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Every text field of the app: a soft filled box with rounded corners that
/// turns white and gets a brand-coloured outline when focused. Typed text is
/// medium 16 (bodyLarge), hints regular 15 and muted.
class TextFieldTheme {
  TextFieldTheme._();

  static const radius = 14.0;

  static InputDecorationTheme lightInputDecorationTheme = _theme(
    fill: const Color(0xFFF7F6FA),
    focusedFill: Colors.white,
    outline: AppColors.lightGreySubtle,
    primary: AppColors.primaryColor,
    muted: AppColors.lightGreyText,
    label: Colors.black,
  );

  static InputDecorationTheme darkInputDecorationTheme = _theme(
    fill: AppColors.darkSurfaceHigh,
    focusedFill: AppColors.darkSurfaceHighest,
    outline: AppColors.darkOutline,
    primary: AppColors.darkPrimaryColor,
    muted: AppColors.darkTextMuted,
    label: Colors.white,
  );

  static InputDecorationTheme _theme({
    required Color fill,
    required Color focusedFill,
    required Color outline,
    required Color primary,
    required Color muted,
    required Color label,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );
    const error = Color(0xFFE5484D);

    return InputDecorationTheme(
      filled: true,
      // White while typing: the field being edited stands out.
      fillColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.focused) ? focusedFill : fill,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      errorMaxLines: 3,
      prefixIconColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.focused) ? primary : muted,
      ),
      suffixIconColor: muted,
      labelStyle: TextStyle(
        color: muted,
        fontSize: 15,
        fontWeight: FontWeight.normal,
      ),
      floatingLabelStyle: TextStyle(
        color: primary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      // Regular and muted: a bold hint read like something already typed.
      hintStyle: TextStyle(
        color: muted,
        fontSize: 15,
        fontWeight: FontWeight.normal,
      ),
      errorStyle: const TextStyle(
        color: error,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      border: border(outline),
      enabledBorder: border(outline),
      disabledBorder: border(outline.withValues(alpha: 0.5)),
      focusedBorder: border(primary, 1.6),
      errorBorder: border(error.withValues(alpha: 0.7)),
      focusedErrorBorder: border(error, 1.6),
    );
  }
}
