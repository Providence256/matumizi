import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/themes/app_elevated_button.dart';
import 'package:expense_tracker/themes/app_text_theme.dart';
import 'package:expense_tracker/themes/text_field_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  AppTheme._();

  /// Android: the new screen fades in while sliding over the old one (the
  /// modern Android motion); iOS keeps its native slide from the right.
  static const _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  );

  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: Colors.white,
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryColor,
    ),
    fontFamily: 'Poppins',
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryColor,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySurfaceLight,
      secondary: AppColors.secondaryColor,
      onSecondary: Colors.white,
      error: Colors.red,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Colors.black,
      outline: AppColors.lightGrey,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      elevation: 0,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primaryColor,
      unselectedItemColor: Colors.grey,
    ),
    pageTransitionsTheme: _pageTransitions,
    textTheme: AppTextTheme.lightTextTheme,
    elevatedButtonTheme: AppElevatedButton.lightElevatedButton,
    inputDecorationTheme: TextFieldTheme.lightInputDecorationTheme,
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    canvasColor: AppColors.darkBackground,
    // Filled buttons keep the deep brand purple (white text stays crisp);
    // the brighter one is for text, icons and active states.
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
    ),
    fontFamily: 'Poppins',
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimaryColor,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFF2C1D4A),
      onPrimaryContainer: Color(0xFFE7DAFF),
      secondary: Color(0xFFFF7A4D),
      onSecondary: Colors.white,
      error: Color(0xFFFF5C5C),
      onError: Colors.white,
      surface: AppColors.darkSurface,
      onSurface: Color(0xFFF3F1F7),
      onSurfaceVariant: AppColors.darkTextMuted,
      surfaceContainerLowest: AppColors.darkBackground,
      surfaceContainerLow: Color(0xFF131218),
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      surfaceContainerHighest: AppColors.darkSurfaceHighest,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutlineSubtle,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Colors.white,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      elevation: 0,
    ),
    // The tab bar sits on a card-level surface, a step above the page.
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkSurface,
      selectedItemColor: AppColors.darkPrimaryColor,
      unselectedItemColor: AppColors.darkTextMuted,
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: AppColors.darkSurface,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.darkSurfaceHigh,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSurfaceHigh,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.darkSurfaceHigh,
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: AppColors.darkSurfaceHigh,
      surfaceTintColor: Colors.transparent,
    ),
    timePickerTheme: const TimePickerThemeData(
      backgroundColor: AppColors.darkSurfaceHigh,
    ),
    // Soft borders instead of white outlines on chips.
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.darkSurfaceHigh,
      side: const BorderSide(color: AppColors.darkOutline),
      selectedColor: AppColors.secondaryColor,
      checkmarkColor: Colors.white,
      labelStyle: const TextStyle(color: Color(0xFFF3F1F7)),
      secondaryLabelStyle: const TextStyle(color: Colors.white),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.darkOutline),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.darkOutlineSubtle),
    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : AppColors.darkOutline,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.darkSurfaceHighest,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
    pageTransitionsTheme: _pageTransitions,
    textTheme: AppTextTheme.darkTextTheme,
    elevatedButtonTheme: AppElevatedButton.darkElevatedButton,
    inputDecorationTheme: TextFieldTheme.darkInputDecorationTheme,
  );
}
