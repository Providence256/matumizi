// To add a token: add the field to the constructor, both modes, copyWith
// and lerp.
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/app_palette.dart';

/// Text styles beyond the [TextTheme]: hero cards, cards, amounts.
/// Read them with `context.textStyles`.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.heroLabel,
    required this.heroAmount,
    required this.heroCaption,
    required this.heroAmountSmall,
    required this.menuLabel,
    required this.itemTitle,
    required this.itemTitleSmall,
    required this.reminderName,
    required this.itemTitleLarge,
    required this.sectionTitle,
    required this.itemMuted,
    required this.itemMutedLarge,
    required this.itemAmount,
    required this.itemAmountSmall,
    required this.itemAmountMedium,
    required this.itemAmountLarge,
    required this.itemAmountTotal,
    required this.badgeLabel,
    required this.groupLabel,
    required this.buttonLabel,
    required this.codeBadge,
    required this.optionLabel,
    required this.chartAxis,
    required this.chartTooltip,
    required this.chartSlice,
    required this.splashWordmark,
    required this.splashTagline,
    required this.splashMessage,
    required this.mediaTitle,
    required this.tileLabel,
    required this.amountInput,
    required this.buttonLabelSmall,
    required this.segmentLabel,
    required this.detailValue,
    required this.calendarDay,
    required this.calendarWeekday,
    required this.calendarControls,
    required this.fieldSublabel,
    required this.fieldValue,
    required this.sectionLabel,
    required this.itemMutedSmall,
    required this.categoryLabel,
    required this.walletBadge,
    required this.walletName,
    required this.walletBalance,
    required this.walletCaption,
    required this.walletCode,
    required this.rowLabel,
    required this.rowValue,
    required this.amountInputLarge,
    required this.currencyCode,
    required this.subtitle,
    required this.flag,
    required this.chipCaption,
    required this.avatarInitials,
    required this.dialogTitle,
  });

  /// Built from the text theme and palette of the same mode.
  factory AppTextStyles.from(TextTheme t, AppPalette p) => AppTextStyles(
    heroLabel: t.titleMedium!.copyWith(
      color: p.onAccent.withValues(alpha: 0.85),
      fontWeight: FontWeight.w500,
    ),
    heroAmount: t.headlineLarge!.copyWith(
      color: p.onAccent,
      fontWeight: FontWeight.w700,
    ),
    heroCaption: t.titleSmall!.copyWith(
      color: p.onAccent.withValues(alpha: 0.85),
    ),
    heroAmountSmall: t.headlineLarge!.copyWith(
      color: p.onAccent,
      fontWeight: FontWeight.w700,
      fontSize: 24,
    ),
    menuLabel: t.bodyLarge!.copyWith(fontSize: 15),
    itemTitle: t.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 16,
    ),
    itemTitleSmall: t.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 15,
    ),
    reminderName: t.titleSmall!.copyWith(
      fontWeight: FontWeight.w600,
      fontSize: 14,
    ),
    itemTitleLarge: t.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 17,
    ),
    sectionTitle: t.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 18,
    ),
    itemMuted: t.labelLarge!.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.normal,
      color: p.textMuted,
    ),
    itemMutedLarge: t.labelLarge!.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      color: p.textMuted,
    ),
    itemAmount: t.titleLarge!.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    itemAmountSmall: t.titleLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),
    itemAmountMedium: t.titleLarge!.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
    itemAmountLarge: t.titleLarge!.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w700,
    ),
    itemAmountTotal: t.labelLarge!.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: p.textMuted,
    ),
    badgeLabel: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
    groupLabel: t.labelLarge!.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: p.textMuted,
    ),
    // Button labels name the family: a button's text style replaces the
    // inherited one, which had it.
    buttonLabel: TextStyle(
      fontFamily: t.bodyMedium!.fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
    codeBadge: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
    optionLabel: t.labelLarge!.copyWith(fontSize: 12.5),
    chartAxis: t.titleSmall!.copyWith(color: p.neutral, fontSize: 11),
    chartTooltip: TextStyle(
      color: p.onAccent,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    ),
    chartSlice: TextStyle(
      color: p.onAccent,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    ),
    splashWordmark: t.displaySmall!.copyWith(
      color: p.splashWordmark,
      fontWeight: FontWeight.w700,
      fontSize: 40,
      letterSpacing: -0.5,
    ),
    splashTagline: t.titleMedium!.copyWith(
      color: p.splashText,
      fontWeight: FontWeight.w600,
    ),
    splashMessage: t.bodyMedium!.copyWith(color: p.splashText, height: 1.5),
    mediaTitle: TextStyle(color: p.onMedia, fontSize: 16),
    tileLabel: t.bodySmall!.copyWith(fontSize: 13, color: p.neutral),
    amountInput: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    buttonLabelSmall: TextStyle(
      fontFamily: t.bodyMedium!.fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.bold,
    ),
    segmentLabel: t.labelLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),
    detailValue: t.bodyLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
    calendarDay: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    calendarWeekday: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: p.brand,
      letterSpacing: 0.5,
    ),
    calendarControls: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
    fieldSublabel: TextStyle(fontSize: 11, color: p.textPlaceholder),
    fieldValue: const TextStyle(fontSize: 15),
    sectionLabel: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: p.textSection,
      letterSpacing: 0.4,
    ),
    itemMutedSmall: t.labelLarge!.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: p.textMuted,
    ),
    categoryLabel: t.titleSmall!.copyWith(fontSize: 12, height: 1.3),
    walletBadge: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    walletName: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    walletBalance: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
    walletCaption: const TextStyle(fontSize: 12),
    walletCode: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.5,
    ),
    rowLabel: t.bodyLarge!.copyWith(fontSize: 14),
    rowValue: t.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 14,
    ),
    amountInputLarge: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    currencyCode: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    subtitle: t.labelLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.normal,
      color: p.textMuted,
    ),
    flag: const TextStyle(fontSize: 22),
    chipCaption: t.labelMedium!.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
    avatarInitials: const TextStyle(fontSize: 1, fontWeight: FontWeight.w600),
    dialogTitle: t.headlineSmall!.copyWith(fontSize: 20),
  );

  /// "Total balance": the label of a hero card.
  final TextStyle heroLabel;

  /// The amount of a hero card.
  final TextStyle heroAmount;

  /// A secondary line of a hero card.
  final TextStyle heroCaption;

  /// A smaller hero amount (several on one card).
  final TextStyle heroAmountSmall;

  /// The label of a menu row.
  final TextStyle menuLabel;

  /// "Salle", "Vacances", "Marie": 16, bold.
  final TextStyle itemTitle;

  /// A row title in a list: 15, bold.
  final TextStyle itemTitleSmall;

  /// A reminder's name in the list, and the daily reminder's title.
  final TextStyle reminderName;

  /// The title of a detail screen: 17, bold.
  final TextStyle itemTitleLarge;

  /// "Mes comptes": the title of a section, 18, bold.
  final TextStyle sectionTitle;

  /// Secondary lines: 13, regular, muted.
  final TextStyle itemMuted;

  /// A muted line in a larger size: 14.
  final TextStyle itemMutedLarge;

  /// The key amount of a card: 20, bold.
  final TextStyle itemAmount;

  /// The amount of a list row: 15, bold.
  final TextStyle itemAmountSmall;

  /// The amount of a larger row: 16, bold.
  final TextStyle itemAmountMedium;

  /// The amount of a debt or subscription card: 17, bold.
  final TextStyle itemAmountLarge;

  /// "sur 2 000,00 €" after an amount.
  final TextStyle itemAmountTotal;

  /// Initials in a badge (colour given by the badge).
  final TextStyle badgeLabel;

  /// The title above a grouped list.
  final TextStyle groupLabel;

  /// The label of the main buttons.
  final TextStyle buttonLabel;

  /// "FR", "EN": a short code in a badge.
  final TextStyle codeBadge;

  /// The name under a picture to choose (theme, account icon).
  final TextStyle optionLabel;

  /// Axis labels: small and fixed, they share narrow slots.
  final TextStyle chartAxis;

  /// The text of a chart tooltip.
  final TextStyle chartTooltip;

  /// The percentage on a pie slice.
  final TextStyle chartSlice;

  /// The "matumizi" wordmark on the welcome screen.
  final TextStyle splashWordmark;

  /// What the app is, under the wordmark.
  final TextStyle splashTagline;

  /// The sentence that says what the app does for you.
  final TextStyle splashMessage;

  /// The counter above a full-screen photo.
  final TextStyle mediaTitle;

  /// The label of a small tile ("Ajouter").
  final TextStyle tileLabel;

  /// An amount being typed.
  final TextStyle amountInput;

  /// A small button's label ("EUR").
  final TextStyle buttonLabelSmall;

  /// Expense / Income in the type selector.
  final TextStyle segmentLabel;

  /// A value under its label in a detail screen.
  final TextStyle detailValue;

  /// The days of the date pickers.
  final TextStyle calendarDay;

  /// The weekday names of the date pickers.
  final TextStyle calendarWeekday;

  /// The month and year of the date pickers.
  final TextStyle calendarControls;

  /// "Date", "Heure" above a picked value.
  final TextStyle fieldSublabel;

  /// A picked value (weight and colour set by the caller).
  final TextStyle fieldValue;

  /// A small label above a form section.
  final TextStyle sectionLabel;

  /// A muted chip label: 12, medium.
  final TextStyle itemMutedSmall;

  /// The name under a category icon (shrunk to fit by the caller).
  final TextStyle categoryLabel;

  /// The "Par défaut" badge of an account card (colours set by the caller).
  final TextStyle walletBadge;

  /// The name on an account card.
  final TextStyle walletName;

  /// The balance on an account card.
  final TextStyle walletBalance;

  /// The currency name on an account card.
  final TextStyle walletCaption;

  /// The currency code on an account card.
  final TextStyle walletCode;

  /// A row name in a compact list (account shares).
  final TextStyle rowLabel;

  /// A bold value at the end of such a row.
  final TextStyle rowValue;

  /// The first balance, typed during the setup.
  final TextStyle amountInputLarge;

  /// A currency code beside an amount field (colour set by the caller).
  final TextStyle currencyCode;

  /// The sentence under a screen title: 15, muted.
  final TextStyle subtitle;

  /// A flag emoji.
  final TextStyle flag;

  /// The name under a category to pick.
  final TextStyle chipCaption;

  /// Initials in an avatar, at size 1: scale with `apply(fontSizeFactor:)`.
  final TextStyle avatarInitials;

  /// The title of a dialog.
  final TextStyle dialogTitle;

  @override
  AppTextStyles copyWith({
    TextStyle? heroLabel,
    TextStyle? heroAmount,
    TextStyle? heroCaption,
    TextStyle? heroAmountSmall,
    TextStyle? menuLabel,
    TextStyle? itemTitle,
    TextStyle? itemTitleSmall,
    TextStyle? reminderName,
    TextStyle? itemTitleLarge,
    TextStyle? sectionTitle,
    TextStyle? itemMuted,
    TextStyle? itemMutedLarge,
    TextStyle? itemAmount,
    TextStyle? itemAmountSmall,
    TextStyle? itemAmountMedium,
    TextStyle? itemAmountLarge,
    TextStyle? itemAmountTotal,
    TextStyle? badgeLabel,
    TextStyle? groupLabel,
    TextStyle? buttonLabel,
    TextStyle? codeBadge,
    TextStyle? optionLabel,
    TextStyle? chartAxis,
    TextStyle? chartTooltip,
    TextStyle? chartSlice,
    TextStyle? splashWordmark,
    TextStyle? splashTagline,
    TextStyle? splashMessage,
    TextStyle? mediaTitle,
    TextStyle? tileLabel,
    TextStyle? amountInput,
    TextStyle? buttonLabelSmall,
    TextStyle? segmentLabel,
    TextStyle? detailValue,
    TextStyle? calendarDay,
    TextStyle? calendarWeekday,
    TextStyle? calendarControls,
    TextStyle? fieldSublabel,
    TextStyle? fieldValue,
    TextStyle? sectionLabel,
    TextStyle? itemMutedSmall,
    TextStyle? categoryLabel,
    TextStyle? walletBadge,
    TextStyle? walletName,
    TextStyle? walletBalance,
    TextStyle? walletCaption,
    TextStyle? walletCode,
    TextStyle? rowLabel,
    TextStyle? rowValue,
    TextStyle? amountInputLarge,
    TextStyle? currencyCode,
    TextStyle? subtitle,
    TextStyle? flag,
    TextStyle? chipCaption,
    TextStyle? avatarInitials,
    TextStyle? dialogTitle,
  }) {
    return AppTextStyles(
      heroLabel: heroLabel ?? this.heroLabel,
      heroAmount: heroAmount ?? this.heroAmount,
      heroCaption: heroCaption ?? this.heroCaption,
      heroAmountSmall: heroAmountSmall ?? this.heroAmountSmall,
      menuLabel: menuLabel ?? this.menuLabel,
      itemTitle: itemTitle ?? this.itemTitle,
      itemTitleSmall: itemTitleSmall ?? this.itemTitleSmall,
      reminderName: reminderName ?? this.reminderName,
      itemTitleLarge: itemTitleLarge ?? this.itemTitleLarge,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      itemMuted: itemMuted ?? this.itemMuted,
      itemMutedLarge: itemMutedLarge ?? this.itemMutedLarge,
      itemAmount: itemAmount ?? this.itemAmount,
      itemAmountSmall: itemAmountSmall ?? this.itemAmountSmall,
      itemAmountMedium: itemAmountMedium ?? this.itemAmountMedium,
      itemAmountLarge: itemAmountLarge ?? this.itemAmountLarge,
      itemAmountTotal: itemAmountTotal ?? this.itemAmountTotal,
      badgeLabel: badgeLabel ?? this.badgeLabel,
      groupLabel: groupLabel ?? this.groupLabel,
      buttonLabel: buttonLabel ?? this.buttonLabel,
      codeBadge: codeBadge ?? this.codeBadge,
      optionLabel: optionLabel ?? this.optionLabel,
      chartAxis: chartAxis ?? this.chartAxis,
      chartTooltip: chartTooltip ?? this.chartTooltip,
      chartSlice: chartSlice ?? this.chartSlice,
      splashWordmark: splashWordmark ?? this.splashWordmark,
      splashTagline: splashTagline ?? this.splashTagline,
      splashMessage: splashMessage ?? this.splashMessage,
      mediaTitle: mediaTitle ?? this.mediaTitle,
      tileLabel: tileLabel ?? this.tileLabel,
      amountInput: amountInput ?? this.amountInput,
      buttonLabelSmall: buttonLabelSmall ?? this.buttonLabelSmall,
      segmentLabel: segmentLabel ?? this.segmentLabel,
      detailValue: detailValue ?? this.detailValue,
      calendarDay: calendarDay ?? this.calendarDay,
      calendarWeekday: calendarWeekday ?? this.calendarWeekday,
      calendarControls: calendarControls ?? this.calendarControls,
      fieldSublabel: fieldSublabel ?? this.fieldSublabel,
      fieldValue: fieldValue ?? this.fieldValue,
      sectionLabel: sectionLabel ?? this.sectionLabel,
      itemMutedSmall: itemMutedSmall ?? this.itemMutedSmall,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      walletBadge: walletBadge ?? this.walletBadge,
      walletName: walletName ?? this.walletName,
      walletBalance: walletBalance ?? this.walletBalance,
      walletCaption: walletCaption ?? this.walletCaption,
      walletCode: walletCode ?? this.walletCode,
      rowLabel: rowLabel ?? this.rowLabel,
      rowValue: rowValue ?? this.rowValue,
      amountInputLarge: amountInputLarge ?? this.amountInputLarge,
      currencyCode: currencyCode ?? this.currencyCode,
      subtitle: subtitle ?? this.subtitle,
      flag: flag ?? this.flag,
      chipCaption: chipCaption ?? this.chipCaption,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      dialogTitle: dialogTitle ?? this.dialogTitle,
    );
  }

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other is! AppTextStyles) return this;
    return AppTextStyles(
      heroLabel: TextStyle.lerp(heroLabel, other.heroLabel, t)!,
      heroAmount: TextStyle.lerp(heroAmount, other.heroAmount, t)!,
      heroCaption: TextStyle.lerp(heroCaption, other.heroCaption, t)!,
      heroAmountSmall: TextStyle.lerp(
        heroAmountSmall,
        other.heroAmountSmall,
        t,
      )!,
      menuLabel: TextStyle.lerp(menuLabel, other.menuLabel, t)!,
      itemTitle: TextStyle.lerp(itemTitle, other.itemTitle, t)!,
      itemTitleSmall: TextStyle.lerp(itemTitleSmall, other.itemTitleSmall, t)!,
      reminderName: TextStyle.lerp(reminderName, other.reminderName, t)!,
      itemTitleLarge: TextStyle.lerp(itemTitleLarge, other.itemTitleLarge, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      itemMuted: TextStyle.lerp(itemMuted, other.itemMuted, t)!,
      itemMutedLarge: TextStyle.lerp(itemMutedLarge, other.itemMutedLarge, t)!,
      itemAmount: TextStyle.lerp(itemAmount, other.itemAmount, t)!,
      itemAmountSmall: TextStyle.lerp(
        itemAmountSmall,
        other.itemAmountSmall,
        t,
      )!,
      itemAmountMedium: TextStyle.lerp(
        itemAmountMedium,
        other.itemAmountMedium,
        t,
      )!,
      itemAmountLarge: TextStyle.lerp(
        itemAmountLarge,
        other.itemAmountLarge,
        t,
      )!,
      itemAmountTotal: TextStyle.lerp(
        itemAmountTotal,
        other.itemAmountTotal,
        t,
      )!,
      badgeLabel: TextStyle.lerp(badgeLabel, other.badgeLabel, t)!,
      groupLabel: TextStyle.lerp(groupLabel, other.groupLabel, t)!,
      buttonLabel: TextStyle.lerp(buttonLabel, other.buttonLabel, t)!,
      codeBadge: TextStyle.lerp(codeBadge, other.codeBadge, t)!,
      optionLabel: TextStyle.lerp(optionLabel, other.optionLabel, t)!,
      chartAxis: TextStyle.lerp(chartAxis, other.chartAxis, t)!,
      chartTooltip: TextStyle.lerp(chartTooltip, other.chartTooltip, t)!,
      chartSlice: TextStyle.lerp(chartSlice, other.chartSlice, t)!,
      splashWordmark: TextStyle.lerp(splashWordmark, other.splashWordmark, t)!,
      splashTagline: TextStyle.lerp(splashTagline, other.splashTagline, t)!,
      splashMessage: TextStyle.lerp(splashMessage, other.splashMessage, t)!,
      mediaTitle: TextStyle.lerp(mediaTitle, other.mediaTitle, t)!,
      tileLabel: TextStyle.lerp(tileLabel, other.tileLabel, t)!,
      amountInput: TextStyle.lerp(amountInput, other.amountInput, t)!,
      buttonLabelSmall: TextStyle.lerp(
        buttonLabelSmall,
        other.buttonLabelSmall,
        t,
      )!,
      segmentLabel: TextStyle.lerp(segmentLabel, other.segmentLabel, t)!,
      detailValue: TextStyle.lerp(detailValue, other.detailValue, t)!,
      calendarDay: TextStyle.lerp(calendarDay, other.calendarDay, t)!,
      calendarWeekday: TextStyle.lerp(
        calendarWeekday,
        other.calendarWeekday,
        t,
      )!,
      calendarControls: TextStyle.lerp(
        calendarControls,
        other.calendarControls,
        t,
      )!,
      fieldSublabel: TextStyle.lerp(fieldSublabel, other.fieldSublabel, t)!,
      fieldValue: TextStyle.lerp(fieldValue, other.fieldValue, t)!,
      sectionLabel: TextStyle.lerp(sectionLabel, other.sectionLabel, t)!,
      itemMutedSmall: TextStyle.lerp(itemMutedSmall, other.itemMutedSmall, t)!,
      categoryLabel: TextStyle.lerp(categoryLabel, other.categoryLabel, t)!,
      walletBadge: TextStyle.lerp(walletBadge, other.walletBadge, t)!,
      walletName: TextStyle.lerp(walletName, other.walletName, t)!,
      walletBalance: TextStyle.lerp(walletBalance, other.walletBalance, t)!,
      walletCaption: TextStyle.lerp(walletCaption, other.walletCaption, t)!,
      walletCode: TextStyle.lerp(walletCode, other.walletCode, t)!,
      rowLabel: TextStyle.lerp(rowLabel, other.rowLabel, t)!,
      rowValue: TextStyle.lerp(rowValue, other.rowValue, t)!,
      amountInputLarge: TextStyle.lerp(
        amountInputLarge,
        other.amountInputLarge,
        t,
      )!,
      currencyCode: TextStyle.lerp(currencyCode, other.currencyCode, t)!,
      subtitle: TextStyle.lerp(subtitle, other.subtitle, t)!,
      flag: TextStyle.lerp(flag, other.flag, t)!,
      chipCaption: TextStyle.lerp(chipCaption, other.chipCaption, t)!,
      avatarInitials: TextStyle.lerp(avatarInitials, other.avatarInitials, t)!,
      dialogTitle: TextStyle.lerp(dialogTitle, other.dialogTitle, t)!,
    );
  }
}
