import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/theme/app_palette.dart';
import 'package:matumizi/src/theme/app_shapes.dart';

/// The dialogs and the date and time pickers: the cards' corners, and the
/// accent (orange) for what is selected, as in the calendar_date_picker2
/// dialogs, which take their colours from their config.
class PickerTheme {
  PickerTheme._();

  static RoundedRectangleBorder _shape(AppShapes shapes) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(shapes.card));

  /// [on] when selected; otherwise [off], or Material's default if null.
  static WidgetStateProperty<Color?> _selected(Color on, [Color? off]) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? on : off,
      );

  /// The same for the time picker, which takes colours.
  static Color _selectedColor(Color on, Color off) =>
      WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected) ? on : off,
      );

  static ButtonStyle _action(AppPalette palette) =>
      TextButton.styleFrom(foregroundColor: palette.accent);

  static DialogThemeData dialog(AppShapes shapes, {Color? background}) =>
      DialogThemeData(
        backgroundColor: background,
        surfaceTintColor: background == null ? null : Colors.transparent,
        shape: _shape(shapes),
      );

  static DatePickerThemeData date(
    AppPalette palette,
    AppShapes shapes, {
    Color? background,
  }) {
    final accent = palette.accent;
    return DatePickerThemeData(
      backgroundColor: background,
      surfaceTintColor: background == null ? null : Colors.transparent,
      shape: _shape(shapes),
      dayBackgroundColor: _selected(accent),
      dayForegroundColor: _selected(palette.onAccent),
      dayOverlayColor: WidgetStateProperty.all(palette.tint(accent, Tint.soft)),
      todayBackgroundColor: _selected(accent),
      todayForegroundColor: _selected(palette.onAccent, accent),
      todayBorder: BorderSide(color: accent),
      yearBackgroundColor: _selected(accent),
      yearForegroundColor: _selected(palette.onAccent),
      yearOverlayColor: WidgetStateProperty.all(
        palette.tint(accent, Tint.soft),
      ),
      confirmButtonStyle: _action(palette),
      cancelButtonStyle: _action(palette),
    );
  }

  /// [idle] fills the dial and the unselected hour or minute: Material's
  /// default is the page colour in light mode, so they didn't show.
  static TimePickerThemeData time(
    AppPalette palette,
    AppShapes shapes, {
    required Color idle,
    required Color onSurface,
    Color? background,
  }) {
    final accent = palette.accent;
    final selectedFill = palette.tint(accent, Tint.field);
    return TimePickerThemeData(
      backgroundColor: background,
      shape: _shape(shapes),
      dialHandColor: accent,
      dialBackgroundColor: idle,
      dialTextColor: _selectedColor(palette.onAccent, onSurface),
      hourMinuteColor: _selectedColor(selectedFill, idle),
      hourMinuteTextColor: _selectedColor(accent, onSurface),
      dayPeriodColor: _selectedColor(selectedFill, Colors.transparent),
      dayPeriodTextColor: _selectedColor(accent, onSurface),
      confirmButtonStyle: _action(palette),
      cancelButtonStyle: _action(palette),
      // Material's, with the accent around the field being typed in. Set
      // here, it replaces Material's whole decoration.
      inputDecorationTheme: InputDecorationThemeData(
        contentPadding: EdgeInsets.zero,
        filled: true,
        fillColor: idle,
        focusColor: selectedFill,
        enabledBorder: _field(Colors.transparent),
        focusedBorder: _field(accent, 2),
        errorBorder: _field(palette.danger, 2),
        focusedErrorBorder: _field(palette.danger, 2),
        hintStyle: _digits.copyWith(color: onSurface.withValues(alpha: 0.36)),
        errorStyle: const TextStyle(fontSize: 0),
      ),
    );
  }

  static OutlineInputBorder _field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: color, width: width),
      );

  /// The typed-in hour and minute: Material's (display medium).
  static const _digits = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 45,
    height: 52 / 45,
  );

  /// The fill of the dial and the idle hour or minute.
  static const lightIdle = AppColors.lightGreySubtle;
  static const darkIdle = AppColors.darkSurfaceHighest;
}
