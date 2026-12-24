import 'package:clock/clock.dart';
import 'dart:io';

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/transaction/domain/transaction_csv.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes [transactions] to a CSV file and opens the share sheet (mail,
/// Drive, messaging apps...).
Future<void> shareTransactionsCsv(
  BuildContext context,
  WidgetRef ref,
  List<Transaction> transactions,
) async {
  final l10n = context.l10n;
  final analytics = ref.read(analyticsServiceProvider);
  final categories = {
    for (final c
        in ref.read(categoriesListProvider).value ?? const <Category>[])
      c.id: c.displayTitle(l10n),
  };
  final accounts = {for (final a in ref.read(accountsProvider)) a.id: a.name};
  final csv = TransactionCsv(
    l10n: l10n,
    languageCode: Localizations.localeOf(context).languageCode,
    categoryTitle: (id) => categories[id] ?? '',
    accountName: (id) => accounts[id] ?? l10n.deletedAccount,
  ).build(transactions);

  // iPad: the share popover needs an anchor.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;

  final folder = await getTemporaryDirectory();
  final file = File(
    p.join(
      folder.path,
      'transactions_${DateFormat('yyyy-MM-dd').format(clock.now())}.csv',
    ),
  );
  await file.writeAsString(csv, flush: true);

  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv')],
      subject: l10n.exportSubject,
      sharePositionOrigin: origin,
    ),
  );
  analytics.track(AnalyticsEvent.dataExported(ExportFormat.csv));
}
