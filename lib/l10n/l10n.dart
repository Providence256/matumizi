import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

export 'package:expense_tracker/l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  /// Texts in the app's current language.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
