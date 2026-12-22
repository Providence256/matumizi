import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/about/data/link_launcher.dart';
import 'package:matumizi/src/features/about/domain/app_links.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:toastification/toastification.dart';

/// Opens [uri] outside the app; says so in a toast if nothing could open
/// it. For an email, the toast gives the address so it can be typed in.
Future<void> openLink(BuildContext context, WidgetRef ref, Uri uri) async {
  final l10n = context.l10n;
  final opened = await ref.read(linkLauncherProvider).open(uri);
  if (opened) return;
  toastification.show(
    type: ToastificationType.error,
    style: ToastificationStyle.fillColored,
    title: Text(
      uri.scheme == 'mailto'
          ? l10n.noMailApp(AppLinks.supportEmail)
          : l10n.linkOpenFailed,
    ),
    autoCloseDuration: const Duration(seconds: 6),
    alignment: Alignment.bottomRight,
  );
}
