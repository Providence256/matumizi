import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/theme/app_elevated_button.dart';
import 'package:matumizi/src/theme/app_text_theme.dart';
import 'package:matumizi/src/theme/picker_theme.dart';
import 'package:matumizi/src/theme/text_field_theme.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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

  /// The extensions, added once the theme is built. The text styles derive
  /// from the text theme widgets get from `Theme.of`: the built one with the
  /// script's geometry (line height, baseline) merged in by MaterialApp.
  /// English and French are both "English-like".
  static ThemeData _withExtensions(
    ThemeData base,
    AppPalette palette,
    AppShapes shapes,
    AppSpacing spacing,
  ) => base.copyWith(
    extensions: [
      palette,
      shapes,
      spacing,
      AppMenuColors.light,
      AppTextStyles.from(
        base.typography.englishLike.merge(base.textTheme),
        palette,
      ),
    ],
  );

  static final ThemeData lightTheme = _withExtensions(
    _light,
    AppPalette.light,
    AppShapes.light,
    AppSpacing.light,
  );

  static final ThemeData darkTheme = _withExtensions(
    _dark,
    AppPalette.dark,
    AppShapes.dark,
    AppSpacing.dark,
  );

  static final ThemeData _light = ThemeData(
    scaffoldBackgroundColor: Colors.white,
    // A soft grey handle: the default one is near black.
    bottomSheetTheme: const BottomSheetThemeData(
      dragHandleColor: AppColors.lightGrey,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryColor,
    ),
    fontFamily: 'Poppins',
    colorScheme: const ColorScheme(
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
      // Dividers (under the tabs, Divider): left out, Material falls back
      // to onSurface, a black line.
      outlineVariant: AppColors.lightGreySubtle,
    ),
    appBarTheme: const AppBarTheme(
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
    // The tablets' tab rail: the tab bar's colours.
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Colors.white,
      labelType: NavigationRailLabelType.all,
      indicatorColor: AppColors.primaryColor.withValues(alpha: 0.12),
      selectedIconTheme: const IconThemeData(color: AppColors.primaryColor),
      unselectedIconTheme: const IconThemeData(color: Colors.grey),
      selectedLabelTextStyle: const TextStyle(
        color: AppColors.primaryColor,
        fontSize: 12,
      ),
      unselectedLabelTextStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 12,
      ),
    ),
    dialogTheme: PickerTheme.dialog(AppShapes.light),
    datePickerTheme: PickerTheme.date(AppPalette.light, AppShapes.light),
    timePickerTheme: PickerTheme.time(
      AppPalette.light,
      AppShapes.light,
      idle: PickerTheme.lightIdle,
      onSurface: Colors.black,
    ),
    pageTransitionsTheme: _pageTransitions,
    textTheme: AppTextTheme.lightTextTheme,
    elevatedButtonTheme: AppElevatedButton.lightElevatedButton,
    inputDecorationTheme: TextFieldTheme.lightInputDecorationTheme,
    // List tile titles as before (bold), now that bodyLarge is the lighter
    // text field style.
    listTileTheme: const ListTileThemeData(
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.bold,
        // Required: without a colour the titles were drawn invisible.
        color: Colors.black,
      ),
    ),
  );

  static final ThemeData _dark = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    canvasColor: AppColors.darkBackground,
    // Filled buttons keep the deep brand purple (white text stays crisp);
    // the brighter one is for text, icons and active states.
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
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
    colorScheme: const ColorScheme(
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
      onSurface: AppColors.darkOnSurface,
      onSurfaceVariant: AppColors.darkTextMuted,
      surfaceContainerLowest: AppColors.darkBackground,
      surfaceContainerLow: Color(0xFF131218),
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      surfaceContainerHighest: AppColors.darkSurfaceHighest,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutlineSubtle,
    ),
    appBarTheme: const AppBarTheme(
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
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: AppColors.darkSurface,
      labelType: NavigationRailLabelType.all,
      indicatorColor: AppColors.darkPrimaryColor.withValues(alpha: 0.16),
      selectedIconTheme: const IconThemeData(color: AppColors.darkPrimaryColor),
      unselectedIconTheme: const IconThemeData(color: AppColors.darkTextMuted),
      selectedLabelTextStyle: const TextStyle(
        color: AppColors.darkPrimaryColor,
        fontSize: 12,
      ),
      unselectedLabelTextStyle: const TextStyle(
        color: AppColors.darkTextMuted,
        fontSize: 12,
      ),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: AppColors.darkSurface,
    ),
    dialogTheme: PickerTheme.dialog(
      AppShapes.dark,
      background: AppColors.darkSurfaceHigh,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSurfaceHigh,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.darkSurfaceHigh,
      dragHandleColor: AppColors.darkGrey,
    ),
    datePickerTheme: PickerTheme.date(
      AppPalette.dark,
      AppShapes.dark,
      background: AppColors.darkSurfaceHigh,
    ),
    timePickerTheme: PickerTheme.time(
      AppPalette.dark,
      AppShapes.dark,
      idle: PickerTheme.darkIdle,
      onSurface: AppColors.darkOnSurface,
      background: AppColors.darkSurfaceHigh,
    ),
    // Soft borders instead of white outlines on chips.
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.darkSurfaceHigh,
      side: BorderSide(color: AppColors.darkOutline),
      selectedColor: AppColors.secondaryColor,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(color: AppColors.darkOnSurface),
      secondaryLabelStyle: TextStyle(color: Colors.white),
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
    // List tile titles as before (bold), now that bodyLarge is the lighter
    // text field style.
    listTileTheme: const ListTileThemeData(
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.bold,
        // Required: without a colour the titles were drawn invisible.
        color: Colors.white,
      ),
    ),
  );
}
