import 'package:flutter/material.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:toastification/toastification.dart';

/// Explains why the user is suddenly back on the sign-in screen (see
/// AccountWatcher).
void showSignedOutNotice(AccountStatus reason, AppLocalizations l10n) {
  toastification.show(
    type: ToastificationType.info,
    style: ToastificationStyle.fillColored,
    title: Text(signedOutMessage(reason, l10n)),
    autoCloseDuration: const Duration(seconds: 6),
    alignment: Alignment.bottomRight,
  );
}

/// The message shown for [reason].
String signedOutMessage(AccountStatus reason, AppLocalizations l10n) =>
    switch (reason) {
      AccountStatus.deleted => l10n.signedOutAccountDeleted,
      AccountStatus.disabled => l10n.authErrorUserDisabled,
      _ => l10n.signedOutSessionEnded,
    };
