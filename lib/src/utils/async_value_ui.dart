import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:toastification/toastification.dart';

extension AsyncValueUI on AsyncValue<Object?> {
  /// Shows the error, in the user's language, as a toast. Call it from
  /// `ref.listen` on a controller's state.
  void showToastOnError(BuildContext context) {
    if (isLoading || !hasError) return;
    toastification.show(
      type: ToastificationType.error,
      style: ToastificationStyle.fillColored,
      title: Text(errorMessage(error!, context.l10n)),
      autoCloseDuration: const Duration(seconds: 4),
      alignment: Alignment.bottomRight,
    );
  }
}
