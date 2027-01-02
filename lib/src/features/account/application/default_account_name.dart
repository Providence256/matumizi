import 'package:flutter/widgets.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/localization/app_localizations.dart';

/// The name the app gives the default account ("Main account"), in every
/// language the app speaks.
final Set<String> _defaultNames = {
  for (final locale in AppLocalizations.supportedLocales)
    lookupAppLocalizations(locale).mainAccount,
};

/// [account] with its name in the app's language, when it is the default
/// account still named by the app: created in English, it reads "Compte
/// principal" once the app is in French. A name chosen by the user stays.
///
/// Only for display: the stored name doesn't change, so two phones in
/// different languages don't keep renaming it through the sync.
Account withLocalizedName(Account account, AppLocalizations l10n) {
  if (!account.isDefault) return account;
  if (account.name == l10n.mainAccount) return account;
  if (!_defaultNames.contains(account.name)) return account;
  return account.copyWith(name: l10n.mainAccount);
}

@visibleForTesting
Set<String> get defaultAccountNames => _defaultNames;
