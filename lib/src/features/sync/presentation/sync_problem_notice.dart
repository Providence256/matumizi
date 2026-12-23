import 'package:flutter/material.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:toastification/toastification.dart';

/// Tells the user the cloud refused some of their changes (see
/// SyncFailures): they may not be on their other devices, and support can
/// look into it.
void showSyncProblemNotice(AppLocalizations l10n) {
  toastification.show(
    type: ToastificationType.warning,
    style: ToastificationStyle.fillColored,
    title: Text(l10n.syncProblem),
    autoCloseDuration: const Duration(seconds: 8),
    alignment: Alignment.bottomRight,
  );
}
