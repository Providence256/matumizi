import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/common_widgets/dialog_actions.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:matumizi/src/features/backup/application/backup_importer.dart';
import 'package:matumizi/src/features/backup/domain/backup_format.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/menu_title.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:toastification/toastification.dart';

/// Lets the user pick an export file and returns its text (null: cancelled).
/// A function so tests can hand a file over.
final pickBackupFileProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JSON',
          extensions: ['json'],
          // Some apps (Drive, mail) hand JSON over as plain text or bytes.
          mimeTypes: [
            'application/json',
            'text/plain',
            'application/octet-stream',
          ],
          uniformTypeIdentifiers: ['public.json'],
        ),
      ],
    );
    return file?.readAsString();
  },
);

/// Settings > Account > "Restore from an export": adds back what is missing
/// from a file made by "Export my data" (deleted by mistake, or everything
/// after the account was deleted). What is already here never changes.
class RestoreDataTile extends ConsumerWidget {
  const RestoreDataTile({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final importer = ref.read(backupImporterProvider);
    final logger = ref.read(errorLoggerProvider);
    final analytics = ref.read(analyticsServiceProvider);
    final RestorePlan plan;
    try {
      final text = await ref.read(pickBackupFileProvider)();
      if (text == null) return;
      plan = importer.plan(text);
    } on BackupFileException catch (e) {
      _toast(switch (e.problem) {
        BackupFileProblem.notAnExport => l10n.restoreNotAnExport,
        BackupFileProblem.newerVersion => l10n.restoreNewerVersion,
      }, ToastificationType.error);
      return;
    } catch (e, st) {
      // Picker or file unreadable: logged, so the cause can be found.
      logger.logError(e, st, message: 'Restore: open the file');
      _toast(l10n.restoreFailed, ToastificationType.error);
      return;
    }

    if (plan.isEmpty) {
      _toast(l10n.restoreNothingMissing, ToastificationType.info);
      return;
    }
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmRestoreDialog(plan: plan),
    );
    if (confirmed != true) return;

    try {
      await importer.restore(plan);
      analytics.track(AnalyticsEvent.dataRestored);
      _toast(l10n.restoreDone(plan.count), ToastificationType.success);
    } catch (e, st) {
      logger.logError(e, st, message: 'Restore: add the data');
      _toast(l10n.restoreFailed, ToastificationType.error);
    }
  }

  static void _toast(String message, ToastificationType type) =>
      toastification.show(
        type: type,
        style: ToastificationStyle.fillColored,
        title: Text(message),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.bottomRight,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MenuTile(
      icon: Iconsax.document_upload,
      iconColor: context.menuIcons.restoreData,
      title: context.l10n.restoreFromExport,
      onTap: () => _restore(context, ref),
    );
  }
}

/// "Add 42 missing items?": what the file brings, and that nothing already
/// here changes.
class _ConfirmRestoreDialog extends StatelessWidget {
  const _ConfirmRestoreDialog({required this.plan});

  final RestorePlan plan;

  String _details(AppLocalizations l10n) => [
    l10n.restoreSummary(plan.count),
    l10n.restoreKeepsExisting,
    if (plan.unreadable > 0) l10n.restoreUnreadable(plan.unreadable),
  ].join('\n\n');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.restoreConfirmTitle),
      content: SingleChildScrollView(child: Text(_details(l10n))),
      actions: [
        DialogActions(
          cancelLabel: l10n.cancel,
          onCancel: () => Navigator.of(context).pop(false),
          confirmLabel: l10n.restoreConfirm,
          onConfirm: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
