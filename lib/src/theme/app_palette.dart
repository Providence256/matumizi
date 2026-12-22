// To add a token: add the field to the constructor, both modes, copyWith
// and lerp.
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/app_colors.dart';

/// The app's colours by role, for light and dark mode. Widgets read them
/// with `context.palette` instead of testing the brightness.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brand,
    required this.accent,
    required this.onAccent,
    required this.heroBackground,
    required this.heroBubbleAlpha,
    required this.card,
    required this.cardBorder,
    required this.cardShadow,
    required this.dashboardBorder,
    required this.dashboardShadow,
    required this.control,
    required this.controlThumb,
    required this.controlThumbShadow,
    required this.track,
    required this.outlineIdle,
    required this.textMuted,
    required this.textSubtle,
    required this.neutral,
    required this.income,
    required this.expense,
    required this.success,
    required this.transfer,
    required this.charge,
    required this.warning,
    required this.caution,
    required this.danger,
    required this.dangerTint,
    required this.chartIncome,
    required this.chartExpense,
    required this.chartTrack,
    required this.chartGrid,
    required this.chartTooltip,
    required this.dangerBadge,
    required this.dangerVivid,
    required this.dismiss,
    required this.error,
    required this.miniOutline,
    required this.miniBackground,
    required this.miniLine,
    required this.miniIncome,
    required this.strongTints,
    required this.media,
    required this.onMedia,
    required this.onMediaMuted,
    required this.mediaScrim,
    required this.photoPlaceholder,
    required this.tileFill,
    required this.hairline,
    required this.dateAccent,
    required this.dateIcon,
    required this.timeAccent,
    required this.timeIcon,
    required this.textPlaceholder,
    required this.textSection,
    required this.shade,
    required this.appleButton,
    required this.splashBackground,
    required this.splashWordmark,
    required this.splashText,
    required this.onAppleButton,
    required this.textSecondary,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  static final light = AppPalette(
    brand: AppColors.primaryColor,
    accent: AppColors.secondaryColor,
    onAccent: Colors.white,
    heroBackground: AppColors.primaryColor,
    heroBubbleAlpha: 0.12,
    card: Colors.white,
    cardBorder: AppColors.lightGreySubtle,
    cardShadow: [
      BoxShadow(
        color: AppColors.primaryColor.withValues(alpha: 0.07),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
    dashboardBorder: null,
    dashboardShadow: [
      BoxShadow(
        color: AppColors.primaryColor.withValues(alpha: 0.08),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ],
    control: AppColors.lightGreySubtle,
    controlThumb: Colors.white,
    controlThumbShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.06),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
    track: AppColors.lightGreySubtle,
    outlineIdle: AppColors.lightGrey,
    textMuted: AppColors.lightGreyText,
    textSubtle: Colors.grey.shade600,
    neutral: Colors.grey,
    income: Colors.green.shade600,
    expense: Colors.red.shade600,
    success: const Color(0xFF1FA463),
    transfer: const Color(0xFF3D7BF5),
    charge: const Color(0xFFE5427A),
    warning: Colors.orange.shade700,
    caution: Colors.orange,
    danger: Colors.red,
    dangerTint: Colors.red.withValues(alpha: 0.08),
    chartIncome: AppColors.primaryColor,
    chartExpense: AppColors.secondaryColor,
    chartTrack: AppColors.lightGreySubtle,
    chartGrid: Colors.grey.withValues(alpha: 0.18),
    chartTooltip: const Color(0xFF1F1D27),
    dangerBadge: Colors.red.withValues(alpha: 0.1),
    dangerVivid: const Color(0xFFFF4B4B),
    dismiss: Colors.red.shade400,
    error: Colors.red.shade500,
    miniOutline: AppColors.lightGreySubtle,
    miniBackground: const Color(0xFFF7F6FA),
    miniLine: const Color(0xFFE4E2EA),
    miniIncome: Colors.green,
    strongTints: false,
    media: Colors.black,
    onMedia: Colors.white,
    onMediaMuted: Colors.white70,
    mediaScrim: Colors.black54,
    photoPlaceholder: Colors.grey.withValues(alpha: 0.12),
    tileFill: Colors.grey.shade100,
    hairline: Colors.grey.withValues(alpha: 0.2),
    dateAccent: const Color(0xFF3B6EE0),
    dateIcon: const Color(0xFF3B6EE0),
    timeAccent: const Color(0xFF1D9E75),
    timeIcon: const Color(0xFF1D9E75),
    textPlaceholder: Colors.grey.shade400,
    textSection: const Color(0xFF888888),
    shade: Colors.black,
    appleButton: Colors.black,
    splashBackground: AppColors.splashBackground,
    splashWordmark: AppColors.primaryColor,
    splashText: AppColors.splashText,
    onAppleButton: Colors.white,
    textSecondary: Colors.grey.shade700,
    skeletonBase: const Color(0xFFE6E6EA),
    skeletonHighlight: const Color(0xFFF6F6F8),
  );

  /// The palette of [brightness], whatever the app's theme setting: the
  /// native launch screen's colours, which follow the phone (see
  /// WelcomeView).
  static AppPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static final dark = AppPalette(
    brand: AppColors.primaryColor,
    accent: AppColors.secondaryColor,
    onAccent: Colors.white,
    heroBackground: const Color(0xFF6E2BD6),
    heroBubbleAlpha: 0.08,
    card: AppColors.darkSurfaceHigh,
    cardBorder: AppColors.darkOutlineSubtle,
    cardShadow: null,
    dashboardBorder: AppColors.darkOutlineSubtle,
    dashboardShadow: null,
    control: Colors.white.withValues(alpha: 0.06),
    controlThumb: Colors.white.withValues(alpha: 0.12),
    controlThumbShadow: null,
    track: AppColors.darkSurfaceHighest,
    outlineIdle: AppColors.darkOutline,
    textMuted: AppColors.darkTextMuted,
    textSubtle: Colors.grey.shade600,
    neutral: Colors.grey,
    income: Colors.green.shade600,
    expense: Colors.red.shade600,
    success: const Color(0xFF1FA463),
    transfer: const Color(0xFF3D7BF5),
    charge: const Color(0xFFE5427A),
    warning: Colors.orange.shade700,
    caution: Colors.orange,
    danger: Colors.red,
    dangerTint: Colors.red.withValues(alpha: 0.08),
    chartIncome: AppColors.primaryColor,
    chartExpense: AppColors.secondaryColor,
    chartTrack: AppColors.darkSurfaceHighest.withValues(alpha: 0.6),
    chartGrid: Colors.grey.withValues(alpha: 0.18),
    chartTooltip: const Color(0xFF1F1D27),
    dangerBadge: Colors.red.withValues(alpha: 0.1),
    dangerVivid: const Color(0xFFFF4B4B),
    dismiss: Colors.red.shade400,
    error: Colors.red.shade500,
    miniOutline: AppColors.darkOutline,
    miniBackground: AppColors.darkBackground,
    miniLine: const Color(0xFF3A3645),
    miniIncome: Colors.green,
    strongTints: true,
    media: Colors.black,
    onMedia: Colors.white,
    onMediaMuted: Colors.white70,
    mediaScrim: Colors.black54,
    photoPlaceholder: Colors.grey.withValues(alpha: 0.12),
    tileFill: AppColors.darkSurfaceHigh,
    hairline: Colors.grey.withValues(alpha: 0.2),
    dateAccent: const Color(0xFF3B6EE0),
    dateIcon: const Color(0xFF6E9BFF),
    timeAccent: const Color(0xFF1D9E75),
    timeIcon: const Color(0xFF3CC98F),
    textPlaceholder: Colors.grey.shade400,
    textSection: const Color(0xFF888888),
    shade: Colors.black,
    appleButton: Colors.white,
    splashBackground: AppColors.darkBackground,
    splashWordmark: AppColors.darkPrimaryColor,
    splashText: AppColors.darkSplashText,
    onAppleButton: Colors.black,
    textSecondary: Colors.grey.shade700,
    skeletonBase: const Color(0xFF2C2C2E),
    skeletonHighlight: const Color(0xFF3E3E42),
  );

  /// The brand purple, the same in both modes (filled shapes, charts).
  final Color brand;

  /// The brand orange (expenses in charts, highlights).
  final Color accent;

  /// Text and icons drawn on a filled colour: brand, accent, hero, a category.
  final Color onAccent;

  /// The hero cards; a deeper purple in dark mode, where the bright one glared.
  final Color heroBackground;

  /// Opacity of the hero cards' decorative circles.
  final double heroBubbleAlpha;

  /// Cards and grouped lists: white, a raised surface in dark mode.
  final Color card;

  /// The thin outline of cards and the dividers inside them.
  final Color cardBorder;

  /// The soft purple shadow of cards; none in dark mode.
  final List<BoxShadow>? cardShadow;

  /// The outline of the Home cards: only in dark mode, where they have no shadow.
  final Color? dashboardBorder;

  /// The shadow of the Home cards; none in dark mode.
  final List<BoxShadow>? dashboardShadow;

  /// Resting fill of pills, chips and keys (translucent in dark mode, so it shows on the page and in a sheet).
  final Color control;

  /// The sliding thumb of a segmented control.
  final Color controlThumb;

  /// The shadow under that thumb; none in dark mode.
  final List<BoxShadow>? controlThumbShadow;

  /// Empty part of progress bars.
  final Color track;

  /// Outline of an unselected chip or tile.
  final Color outlineIdle;

  /// Secondary lines of cards and lists.
  final Color textMuted;

  /// Hints and helper texts.
  final Color textSubtle;

  /// Neutral grey: section titles, inactive icons, fallbacks.
  final Color neutral;

  /// Income amounts, kept budgets, deposits.
  final Color income;

  /// Expense amounts, exceeded budgets, withdrawals.
  final Color expense;

  /// Vivid green of the income actions and badges.
  final Color success;

  /// Transfers.
  final Color transfer;

  /// An upcoming subscription charge.
  final Color charge;

  /// A budget close to its limit.
  final Color warning;

  /// Warning icons and notices.
  final Color caution;

  /// Delete buttons and destructive actions.
  final Color danger;

  /// Background of the delete buttons.
  final Color dangerTint;

  /// Income in the charts.
  final Color chartIncome;

  /// Expenses in the charts.
  final Color chartExpense;

  /// The full-height capsule behind each bar.
  final Color chartTrack;

  /// The dashed grid lines.
  final Color chartGrid;

  /// Behind a chart tooltip: dark in both modes.
  final Color chartTooltip;

  /// Behind the icon of a confirmation dialog.
  final Color dangerBadge;

  /// Behind a reminder swiped away to delete it.
  final Color dangerVivid;

  /// Behind a row swiped away to delete it; negative totals.
  final Color dismiss;

  /// A wrong PIN, a failed action.
  final Color error;

  /// The outline of the small app pictures (visible on the dark page).
  final Color miniOutline;

  /// The page of the small app pictures on the Appearance screen.
  final Color miniBackground;

  /// The text lines of those pictures.
  final Color miniLine;

  /// The green dot of those pictures.
  final Color miniIncome;

  /// Tints are stronger in dark mode, where faint ones vanish on the dark surfaces (see [tint]).
  final bool strongTints;

  /// Behind a full-screen photo: black in both modes.
  final Color media;

  /// Text and icons over a photo.
  final Color onMedia;

  /// Secondary icons over a photo.
  final Color onMediaMuted;

  /// The round button over a thumbnail.
  final Color mediaScrim;

  /// Where a missing photo would be.
  final Color photoPlaceholder;

  /// The "add a photo" tile.
  final Color tileFill;

  /// A faint grey outline.
  final Color hairline;

  /// The date of a reminder (its badge tint).
  final Color dateAccent;

  /// The date icon: brighter in dark mode.
  final Color dateIcon;

  /// The time of a reminder (its badge tint).
  final Color timeAccent;

  /// The time icon: brighter in dark mode.
  final Color timeIcon;

  /// A value not chosen yet.
  final Color textPlaceholder;

  /// Small section labels in forms.
  final Color textSection;

  /// What a colour is darkened toward (the account card gradients).
  final Color shade;

  /// Sign in with Apple (brand rule): black in light mode, white in dark.
  final Color appleButton;

  /// Background of the launch and welcome screens (matches the native splash).
  final Color splashBackground;

  /// The "matumizi" wordmark on the welcome screen.
  final Color splashWordmark;

  /// Tagline and message on the welcome screen.
  final Color splashText;

  /// Its label.
  final Color onAppleButton;

  /// Onboarding texts.
  final Color textSecondary;

  /// Loading placeholders.
  final Color skeletonBase;

  /// The light band sweeping over them.
  final Color skeletonHighlight;

  /// [color] at the opacity of [level] in this mode: the soft fill behind
  /// an icon, a selected chip, a gradient.
  Color tint(Color color, Tint level) =>
      color.withValues(alpha: strongTints ? level.dark : level.light);

  /// The tint behind a card's badge.
  Color badgeTint(Color color) => tint(color, Tint.badge);

  /// The tint behind a picker field's icon.
  Color fieldTint(Color color) => tint(color, Tint.field);

  /// The fill of a selected option, in its outline colour.
  Color selectedTint(Color color) => tint(color, Tint.selected);

  @override
  AppPalette copyWith({
    Color? brand,
    Color? accent,
    Color? onAccent,
    Color? heroBackground,
    double? heroBubbleAlpha,
    Color? card,
    Color? cardBorder,
    List<BoxShadow>? cardShadow,
    Color? dashboardBorder,
    List<BoxShadow>? dashboardShadow,
    Color? control,
    Color? controlThumb,
    List<BoxShadow>? controlThumbShadow,
    Color? track,
    Color? outlineIdle,
    Color? textMuted,
    Color? textSubtle,
    Color? neutral,
    Color? income,
    Color? expense,
    Color? success,
    Color? transfer,
    Color? charge,
    Color? warning,
    Color? caution,
    Color? danger,
    Color? dangerTint,
    Color? chartIncome,
    Color? chartExpense,
    Color? chartTrack,
    Color? chartGrid,
    Color? chartTooltip,
    Color? dangerBadge,
    Color? dangerVivid,
    Color? dismiss,
    Color? error,
    Color? miniOutline,
    Color? miniBackground,
    Color? miniLine,
    Color? miniIncome,
    bool? strongTints,
    Color? media,
    Color? onMedia,
    Color? onMediaMuted,
    Color? mediaScrim,
    Color? photoPlaceholder,
    Color? tileFill,
    Color? hairline,
    Color? dateAccent,
    Color? dateIcon,
    Color? timeAccent,
    Color? timeIcon,
    Color? textPlaceholder,
    Color? textSection,
    Color? shade,
    Color? appleButton,
    Color? splashBackground,
    Color? splashWordmark,
    Color? splashText,
    Color? onAppleButton,
    Color? textSecondary,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return AppPalette(
      brand: brand ?? this.brand,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      heroBackground: heroBackground ?? this.heroBackground,
      heroBubbleAlpha: heroBubbleAlpha ?? this.heroBubbleAlpha,
      card: card ?? this.card,
      cardBorder: cardBorder ?? this.cardBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      dashboardBorder: dashboardBorder ?? this.dashboardBorder,
      dashboardShadow: dashboardShadow ?? this.dashboardShadow,
      control: control ?? this.control,
      controlThumb: controlThumb ?? this.controlThumb,
      controlThumbShadow: controlThumbShadow ?? this.controlThumbShadow,
      track: track ?? this.track,
      outlineIdle: outlineIdle ?? this.outlineIdle,
      textMuted: textMuted ?? this.textMuted,
      textSubtle: textSubtle ?? this.textSubtle,
      neutral: neutral ?? this.neutral,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      success: success ?? this.success,
      transfer: transfer ?? this.transfer,
      charge: charge ?? this.charge,
      warning: warning ?? this.warning,
      caution: caution ?? this.caution,
      danger: danger ?? this.danger,
      dangerTint: dangerTint ?? this.dangerTint,
      chartIncome: chartIncome ?? this.chartIncome,
      chartExpense: chartExpense ?? this.chartExpense,
      chartTrack: chartTrack ?? this.chartTrack,
      chartGrid: chartGrid ?? this.chartGrid,
      chartTooltip: chartTooltip ?? this.chartTooltip,
      dangerBadge: dangerBadge ?? this.dangerBadge,
      dangerVivid: dangerVivid ?? this.dangerVivid,
      dismiss: dismiss ?? this.dismiss,
      error: error ?? this.error,
      miniOutline: miniOutline ?? this.miniOutline,
      miniBackground: miniBackground ?? this.miniBackground,
      miniLine: miniLine ?? this.miniLine,
      miniIncome: miniIncome ?? this.miniIncome,
      strongTints: strongTints ?? this.strongTints,
      media: media ?? this.media,
      onMedia: onMedia ?? this.onMedia,
      onMediaMuted: onMediaMuted ?? this.onMediaMuted,
      mediaScrim: mediaScrim ?? this.mediaScrim,
      photoPlaceholder: photoPlaceholder ?? this.photoPlaceholder,
      tileFill: tileFill ?? this.tileFill,
      hairline: hairline ?? this.hairline,
      dateAccent: dateAccent ?? this.dateAccent,
      dateIcon: dateIcon ?? this.dateIcon,
      timeAccent: timeAccent ?? this.timeAccent,
      timeIcon: timeIcon ?? this.timeIcon,
      textPlaceholder: textPlaceholder ?? this.textPlaceholder,
      textSection: textSection ?? this.textSection,
      shade: shade ?? this.shade,
      appleButton: appleButton ?? this.appleButton,
      splashBackground: splashBackground ?? this.splashBackground,
      splashWordmark: splashWordmark ?? this.splashWordmark,
      splashText: splashText ?? this.splashText,
      onAppleButton: onAppleButton ?? this.onAppleButton,
      textSecondary: textSecondary ?? this.textSecondary,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      brand: Color.lerp(brand, other.brand, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      heroBackground: Color.lerp(heroBackground, other.heroBackground, t)!,
      heroBubbleAlpha: lerpDouble(heroBubbleAlpha, other.heroBubbleAlpha, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t),
      dashboardBorder: Color.lerp(dashboardBorder, other.dashboardBorder, t),
      dashboardShadow: BoxShadow.lerpList(
        dashboardShadow,
        other.dashboardShadow,
        t,
      ),
      control: Color.lerp(control, other.control, t)!,
      controlThumb: Color.lerp(controlThumb, other.controlThumb, t)!,
      controlThumbShadow: BoxShadow.lerpList(
        controlThumbShadow,
        other.controlThumbShadow,
        t,
      ),
      track: Color.lerp(track, other.track, t)!,
      outlineIdle: Color.lerp(outlineIdle, other.outlineIdle, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      success: Color.lerp(success, other.success, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      charge: Color.lerp(charge, other.charge, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerTint: Color.lerp(dangerTint, other.dangerTint, t)!,
      chartIncome: Color.lerp(chartIncome, other.chartIncome, t)!,
      chartExpense: Color.lerp(chartExpense, other.chartExpense, t)!,
      chartTrack: Color.lerp(chartTrack, other.chartTrack, t)!,
      chartGrid: Color.lerp(chartGrid, other.chartGrid, t)!,
      chartTooltip: Color.lerp(chartTooltip, other.chartTooltip, t)!,
      dangerBadge: Color.lerp(dangerBadge, other.dangerBadge, t)!,
      dangerVivid: Color.lerp(dangerVivid, other.dangerVivid, t)!,
      dismiss: Color.lerp(dismiss, other.dismiss, t)!,
      error: Color.lerp(error, other.error, t)!,
      miniOutline: Color.lerp(miniOutline, other.miniOutline, t)!,
      miniBackground: Color.lerp(miniBackground, other.miniBackground, t)!,
      miniLine: Color.lerp(miniLine, other.miniLine, t)!,
      miniIncome: Color.lerp(miniIncome, other.miniIncome, t)!,
      strongTints: t < 0.5 ? strongTints : other.strongTints,
      media: Color.lerp(media, other.media, t)!,
      onMedia: Color.lerp(onMedia, other.onMedia, t)!,
      onMediaMuted: Color.lerp(onMediaMuted, other.onMediaMuted, t)!,
      mediaScrim: Color.lerp(mediaScrim, other.mediaScrim, t)!,
      photoPlaceholder: Color.lerp(
        photoPlaceholder,
        other.photoPlaceholder,
        t,
      )!,
      tileFill: Color.lerp(tileFill, other.tileFill, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      dateAccent: Color.lerp(dateAccent, other.dateAccent, t)!,
      dateIcon: Color.lerp(dateIcon, other.dateIcon, t)!,
      timeAccent: Color.lerp(timeAccent, other.timeAccent, t)!,
      timeIcon: Color.lerp(timeIcon, other.timeIcon, t)!,
      textPlaceholder: Color.lerp(textPlaceholder, other.textPlaceholder, t)!,
      textSection: Color.lerp(textSection, other.textSection, t)!,
      shade: Color.lerp(shade, other.shade, t)!,
      appleButton: Color.lerp(appleButton, other.appleButton, t)!,
      splashBackground: Color.lerp(
        splashBackground,
        other.splashBackground,
        t,
      )!,
      splashWordmark: Color.lerp(splashWordmark, other.splashWordmark, t)!,
      splashText: Color.lerp(splashText, other.splashText, t)!,
      onAppleButton: Color.lerp(onAppleButton, other.onAppleButton, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
    );
  }
}

/// How strong a tint is, in light and dark mode: see [AppPalette.tint].
enum Tint {
  /// The far end of a hero gradient.
  faint(0.03, 0.06),

  /// A selected option (theme, currency).
  selected(0.07, 0.14),

  /// A selected currency row.
  selectedRow(0.07, 0.16),

  /// A selected chip (account, category, period).
  chip(0.08, 0.16),

  /// A selectable icon or colour.
  pick(0.1, 0.18),

  /// Soft backgrounds: a filter, a dismiss badge, an icon square.
  soft(0.1, 0.2),

  /// The badge of a card or a list row.
  badge(0.12, 0.2),

  /// The near end of a hero gradient.
  gradient(0.12, 0.22),

  /// A picker field's icon; the hero of a transaction.
  field(0.14, 0.22);

  const Tint(this.light, this.dark);

  final double light;
  final double dark;
}
