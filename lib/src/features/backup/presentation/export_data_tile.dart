import 'package:clock/clock.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/about/data/app_version.dart';
import 'package:matumizi/src/features/backup/application/backup_exporter.dart';
import 'package:matumizi/src/features/backup/domain/backup_format.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/menu_title.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:toastification/toastification.dart';

/// Where the export file is shared: the system share sheet (Files, Drive,
/// e-mail...). A function so tests can see the file instead.
typedef ShareFile = Future<void> Function(XFile file, Rect? origin);

final shareBackupFileProvider = Provider<ShareFile>(
  (ref) => (file, origin) async {
    await SharePlus.instance.share(
      ShareParams(files: [file], sharePositionOrigin: origin),
    );
  },
);

/// Where the file is written before it is shared (the system cleans it).
final backupFolderProvider = Provider<Future<Directory> Function()>(
  (ref) => getTemporaryDirectory,
);

/// Settings > Account > "Export my data": the whole of the user's data in
/// one JSON file (see BackupFormat), to keep or to take elsewhere.
class ExportDataTile extends ConsumerWidget {
  const ExportDataTile({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    // iPad: the share popover needs an anchor.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final version = await ref.read(appVersionProvider.future);
      final text = ref.read(backupExporterProvider).export(appVersion: version);
      final folder = await ref.read(backupFolderProvider)();
      final file = File(
        p.join(folder.path, BackupFormat.fileName(clock.now())),
      );
      await file.writeAsString(text, flush: true);
      await ref.read(shareBackupFileProvider)(
        XFile(file.path, mimeType: 'application/json'),
        origin,
      );
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.dataExported(ExportFormat.backup));
    } catch (e, st) {
      ref.read(errorLoggerProvider).logError(e, st, message: 'Export my data');
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        title: Text(l10n.exportFailed),
        autoCloseDuration: const Duration(seconds: 3),
        alignment: Alignment.bottomRight,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MenuTile(
      icon: Iconsax.document_download,
      iconColor: context.menuIcons.exportData,
      title: context.l10n.exportMyData,
      onTap: () => _export(context, ref),
    );
  }
}
