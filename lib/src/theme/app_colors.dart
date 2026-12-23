import 'package:flutter/material.dart';

class AppColors {
  // Dark mode, in layers of depth: the background is the darkest, cards sit
  // one step lighter, then fields, chips and dialogs. Slightly violet blacks
  // so the brand purple belongs to the page.
  static const Color darkBackground = Color(0xFF0E0D12);
  static const Color darkSurface = Color(0xFF17161D);
  static const Color darkSurfaceHigh = Color(0xFF1F1D27);
  static const Color darkSurfaceHighest = Color(0xFF292633);
  static const Color darkOutline = Color(0xFF34303E);
  static const Color darkOutlineSubtle = Color(0xFF26232E);
  static const Color darkTextMuted = Color(0xFFA9A4B3);
  static const Color darkOnSurface = Color(0xFFF3F1F7);

  static const Color primaryColor = Color(0xFF8635F2);

  /// The brand purple, brighter: on a dark background the original one was
  /// dull and links or active tabs hard to read.
  static const Color darkPrimaryColor = Color(0xFF9E66FF);

  static const Color primarySurfaceLight = Color(0x128635F2);
  static const Color primarySurfaceDark = Color(0x1ABA89F8);

  static const Color secondaryColor = Color(0xFFFF6B39);

  /// Launch and welcome screens: a lavender wash of the brand purple, and
  /// the text on it (same values in flutter_native_splash.yaml).
  static const Color splashBackground = Color(0xFFF7F4FB);
  static const Color splashText = Color(0xFF5B5568);
  static const Color darkSplashText = Color(0xFFC9C4D3);
  static const Color secondaryTextColor = Colors.grey;

  // Light grey
  static const Color lightGrey = Color(0xFFE0DFE5);
  static const Color lightGreyText = Color(0xFF9E9AA7);
  static const Color lightGreySubtle = Color(0xFFF0EFF3);

  //Dark grey
  static const Color darkGrey = Color(0xFF3A3642);
  static const Color darkGreyText = Color(0xFF8B8792);
  static const Color darkGreySubtle = Color(0xFF2A2630);

  /// The colours a savings goal can take (chosen by the user).
  static const goalColors = [
    primaryColor,
    secondaryColor,
    Color(0xFF2E7D32),
    Color(0xFF1565C0),
    Color(0xFF00897B),
    Color(0xFFF9A825),
    Color(0xFFD81B60),
    Color(0xFF6D4C41),
  ];

  static const red = [
    Color(0xFFF66B4A),
    Color(0xFFDD6142),
    Color(0xFFC4563A),
    Color(0xFF632B1D),
    Color(0xFF6C4238),
  ];
  static const limeGreen = [
    Color(0xFF98BF5E),
    Color(0xFF85A651),
    Color(0xFF7A994B),
    Color(0xFF3C4D25),
    Color(0xFF525D40),
  ];
  static const lightBlue = [
    Color(0xFF4091CB),
    Color(0xFF367FB2),
    Color(0xFF3274A3),
    Color(0xFF193951),
    Color(0xFF374D60),
  ];
  static const magenta = [
    Color(0xFFCD4D4B),
    Color(0xFFB44342),
    Color(0xFFA43D3C),
    Color(0xFF521F1E),
    Color(0xFF613A3A),
  ];
  static const pink = [
    Color(0xFFD378B8),
    Color(0xFFBA69A2),
    Color(0xFFA96094),
    Color(0xFF55304A),
    Color(0xFF63485B),
  ];
  static const yellow = [
    Color(0xFFF8AA02),
    Color(0xFFDF9802),
    Color(0xFFC78701),
    Color(0xFF634401),
    Color(0xFF6D5724),
  ];
  static const brown = [
    Color(0xFF936332),
    Color(0xFF7A532A),
    Color(0xFF754F28),
    Color(0xFF3B2714),
    Color(0xFF514233),
  ];
  static const purple = [
    Color(0xFF9737CB),
    Color(0xFF8832B9),
    Color(0xFF7D2CA9),
    Color(0xFF3F1754),
    Color(0xFF503360),
  ];
  static const brightRed = [
    Color(0xFFF10E4B),
    Color(0xFFD90E44),
    Color(0xFFC10A3C),
    Color(0xFF60051E),
    Color(0xFF6A2739),
  ];
  static const brightGreen = [
    Color(0xFF7FBE1D),
    Color(0xFF72AA1C),
    Color(0xFF6A9C1A),
    Color(0xFF344F0D),
    Color(0xFF485B2B),
  ];
  static const aqua = [
    Color(0xFF2DADA5),
    Color(0xFF279993),
    Color(0xFF268F88),
    Color(0xFF144744),
    Color(0xFF305654),
  ];

  static final List<Color> allColors = [
    const Color(0xFF8635F2),
    const Color(0xFF4CAF50),
    const Color(0xFFF66B4A),
    const Color(0xFFC4563A),

    const Color(0xFF7A994B),
    const Color(0xFF3C4D25),
    const Color(0xFF525D40),

    const Color(0xFF4091CB),
    const Color(0xFF3274A3),
    const Color(0xFF193951),
    const Color(0xFF374D60),

    const Color(0xFFCD4D4B),
    const Color(0xFFB44342),
    const Color(0xFF521F1E),
    const Color(0xFF613A3A),

    const Color(0xFFD378B8),
    const Color(0xFFBA69A2),
    const Color(0xFF55304A),
    const Color(0xFF63485B),

    const Color(0xFF3F1754),
    const Color(0xFF503360),

    const Color(0xFFF10E4B),
    const Color(0xFFC10A3C),
    const Color(0xFF60051E),
    const Color(0xFF6A2739),

    const Color(0xFF2DADA5),
    const Color(0xFF144744),
    const Color(0xFF305654),

    const Color(0xFF936332),

    const Color(0xFFF8AA02),
  ];
}
