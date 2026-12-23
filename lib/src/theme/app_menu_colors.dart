// To add a token: add the field to the constructor, both modes, copyWith
// and lerp.
import 'package:flutter/material.dart';

/// The colour of each entry's icon in X.
@immutable
class AppMenuColors extends ThemeExtension<AppMenuColors> {
  const AppMenuColors({
    required this.appearance,
    required this.currency,
    required this.budgetAlerts,
    required this.weeklyRecap,
    required this.paymentReminders,
    required this.deleteAccount,
    required this.appLock,
    required this.changePin,
    required this.biometrics,
    required this.lockDelay,
    required this.accounts,
    required this.subscriptions,
    required this.debts,
    required this.recurring,
    required this.categories,
    required this.reminders,
    required this.settings,
    required this.logout,
    required this.about,
    required this.privacy,
    required this.terms,
    required this.support,
    required this.licenses,
    required this.rateApp,
    required this.exportData,
    required this.restoreData,
  });

  static final light = AppMenuColors(
    appearance: Colors.blueGrey.shade700,
    currency: Colors.teal.shade600,
    budgetAlerts: Colors.orange.shade700,
    weeklyRecap: Colors.indigo.shade400,
    paymentReminders: Colors.pink.shade400,
    deleteAccount: Colors.red.shade600,
    appLock: Colors.blueGrey.shade600,
    changePin: Colors.cyan.shade700,
    biometrics: Colors.green.shade600,
    lockDelay: Colors.amber.shade800,
    accounts: Colors.purple.shade400,
    subscriptions: Colors.pink.shade400,
    debts: Colors.orange.shade700,
    recurring: Colors.deepPurple.shade400,
    categories: Colors.green.shade600,
    reminders: Colors.blue.shade600,
    settings: Colors.teal.shade600,
    logout: Colors.red.shade500,
    about: Colors.deepPurple.shade400,
    privacy: Colors.blue.shade600,
    terms: Colors.blueGrey.shade600,
    support: Colors.teal.shade600,
    licenses: Colors.amber.shade800,
    rateApp: Colors.pink.shade400,
    exportData: Colors.indigo.shade400,
    restoreData: Colors.teal.shade600,
  );

  static final dark = AppMenuColors(
    appearance: Colors.blueGrey.shade700,
    currency: Colors.teal.shade600,
    budgetAlerts: Colors.orange.shade700,
    weeklyRecap: Colors.indigo.shade400,
    paymentReminders: Colors.pink.shade400,
    deleteAccount: Colors.red.shade600,
    appLock: Colors.blueGrey.shade600,
    changePin: Colors.cyan.shade700,
    biometrics: Colors.green.shade600,
    lockDelay: Colors.amber.shade800,
    accounts: Colors.purple.shade400,
    subscriptions: Colors.pink.shade400,
    debts: Colors.orange.shade700,
    recurring: Colors.deepPurple.shade400,
    categories: Colors.green.shade600,
    reminders: Colors.blue.shade600,
    settings: Colors.teal.shade600,
    logout: Colors.red.shade500,
    about: Colors.deepPurple.shade400,
    privacy: Colors.blue.shade600,
    terms: Colors.blueGrey.shade600,
    support: Colors.teal.shade600,
    licenses: Colors.amber.shade800,
    rateApp: Colors.pink.shade400,
    exportData: Colors.indigo.shade400,
    restoreData: Colors.teal.shade600,
  );

  final Color appearance;

  final Color currency;

  final Color budgetAlerts;

  final Color weeklyRecap;

  final Color paymentReminders;

  final Color deleteAccount;

  final Color appLock;

  final Color changePin;

  final Color biometrics;

  final Color lockDelay;

  final Color accounts;

  final Color subscriptions;

  final Color debts;

  final Color recurring;

  final Color categories;

  final Color reminders;

  final Color settings;

  final Color logout;

  final Color about;

  final Color privacy;

  final Color terms;

  final Color support;

  final Color licenses;

  final Color rateApp;

  final Color exportData;

  final Color restoreData;

  @override
  AppMenuColors copyWith({
    Color? appearance,
    Color? currency,
    Color? budgetAlerts,
    Color? weeklyRecap,
    Color? paymentReminders,
    Color? deleteAccount,
    Color? appLock,
    Color? changePin,
    Color? biometrics,
    Color? lockDelay,
    Color? accounts,
    Color? subscriptions,
    Color? debts,
    Color? recurring,
    Color? categories,
    Color? reminders,
    Color? settings,
    Color? logout,
    Color? about,
    Color? privacy,
    Color? terms,
    Color? support,
    Color? licenses,
    Color? rateApp,
    Color? exportData,
    Color? restoreData,
  }) {
    return AppMenuColors(
      appearance: appearance ?? this.appearance,
      currency: currency ?? this.currency,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      weeklyRecap: weeklyRecap ?? this.weeklyRecap,
      paymentReminders: paymentReminders ?? this.paymentReminders,
      deleteAccount: deleteAccount ?? this.deleteAccount,
      appLock: appLock ?? this.appLock,
      changePin: changePin ?? this.changePin,
      biometrics: biometrics ?? this.biometrics,
      lockDelay: lockDelay ?? this.lockDelay,
      accounts: accounts ?? this.accounts,
      subscriptions: subscriptions ?? this.subscriptions,
      debts: debts ?? this.debts,
      recurring: recurring ?? this.recurring,
      categories: categories ?? this.categories,
      reminders: reminders ?? this.reminders,
      settings: settings ?? this.settings,
      logout: logout ?? this.logout,
      about: about ?? this.about,
      privacy: privacy ?? this.privacy,
      terms: terms ?? this.terms,
      support: support ?? this.support,
      licenses: licenses ?? this.licenses,
      rateApp: rateApp ?? this.rateApp,
      exportData: exportData ?? this.exportData,
      restoreData: restoreData ?? this.restoreData,
    );
  }

  @override
  AppMenuColors lerp(AppMenuColors? other, double t) {
    if (other is! AppMenuColors) return this;
    return AppMenuColors(
      appearance: Color.lerp(appearance, other.appearance, t)!,
      currency: Color.lerp(currency, other.currency, t)!,
      budgetAlerts: Color.lerp(budgetAlerts, other.budgetAlerts, t)!,
      weeklyRecap: Color.lerp(weeklyRecap, other.weeklyRecap, t)!,
      paymentReminders: Color.lerp(
        paymentReminders,
        other.paymentReminders,
        t,
      )!,
      deleteAccount: Color.lerp(deleteAccount, other.deleteAccount, t)!,
      appLock: Color.lerp(appLock, other.appLock, t)!,
      changePin: Color.lerp(changePin, other.changePin, t)!,
      biometrics: Color.lerp(biometrics, other.biometrics, t)!,
      lockDelay: Color.lerp(lockDelay, other.lockDelay, t)!,
      accounts: Color.lerp(accounts, other.accounts, t)!,
      subscriptions: Color.lerp(subscriptions, other.subscriptions, t)!,
      debts: Color.lerp(debts, other.debts, t)!,
      recurring: Color.lerp(recurring, other.recurring, t)!,
      categories: Color.lerp(categories, other.categories, t)!,
      reminders: Color.lerp(reminders, other.reminders, t)!,
      settings: Color.lerp(settings, other.settings, t)!,
      logout: Color.lerp(logout, other.logout, t)!,
      about: Color.lerp(about, other.about, t)!,
      privacy: Color.lerp(privacy, other.privacy, t)!,
      terms: Color.lerp(terms, other.terms, t)!,
      support: Color.lerp(support, other.support, t)!,
      licenses: Color.lerp(licenses, other.licenses, t)!,
      rateApp: Color.lerp(rateApp, other.rateApp, t)!,
      exportData: Color.lerp(exportData, other.exportData, t)!,
      restoreData: Color.lerp(restoreData, other.restoreData, t)!,
    );
  }
}
