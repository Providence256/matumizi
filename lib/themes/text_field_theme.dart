import 'package:expense_tracker/constants/app_colors.dart';
import 'package:flutter/material.dart';

class TextFieldTheme {
  TextFieldTheme._();

  static InputDecorationTheme lightInputDecorationTheme = InputDecorationTheme(
    errorMaxLines: 3,
    prefixIconColor: AppColors.primaryColor,
    suffixIconColor: AppColors.primaryColor,
    labelStyle: TextStyle().copyWith(
      color: Colors.black,
      fontSize: 14,
      fontWeight: FontWeight.normal,
    ),
    filled: true,
    contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
    // Muted: in black, a hint read like something already typed.
    hintStyle: TextStyle().copyWith(
      color: AppColors.lightGreyText,
      fontSize: 14,
    ),
    errorStyle: TextStyle().copyWith(
      color: AppColors.secondaryColor.withValues(alpha: 0.8),
    ),
    border: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: AppColors.lightGrey),
      borderRadius: BorderRadius.circular(8),
    ),
    enabledBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: AppColors.lightGrey),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: AppColors.primaryColor),
      borderRadius: BorderRadius.circular(8),
    ),
    errorBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: Colors.red),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedErrorBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: Colors.orange),
      borderRadius: BorderRadius.circular(8),
    ),
  );

  static InputDecorationTheme darkInputDecorationTheme = InputDecorationTheme(
    errorMaxLines: 3,
    prefixIconColor: AppColors.darkPrimaryColor,
    suffixIconColor: AppColors.darkPrimaryColor,
    labelStyle: TextStyle().copyWith(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.normal,
    ),
    filled: true,
    // Fields one step above the cards, hints muted (they read as values in
    // pure white).
    fillColor: AppColors.darkSurfaceHigh,
    contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
    hintStyle: TextStyle().copyWith(
      color: AppColors.darkTextMuted,
      fontSize: 14,
    ),
    errorStyle: TextStyle().copyWith(
      color: AppColors.secondaryColor.withValues(alpha: 0.8),
    ),
    border: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: AppColors.darkOutline),
      borderRadius: BorderRadius.circular(8),
    ),
    enabledBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: AppColors.darkOutline),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: AppColors.darkPrimaryColor),
      borderRadius: BorderRadius.circular(8),
    ),
    errorBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: Colors.red),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedErrorBorder: OutlineInputBorder().copyWith(
      borderSide: BorderSide(color: Colors.orange),
      borderRadius: BorderRadius.circular(8),
    ),
  );
}
