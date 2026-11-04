import 'dart:io';

import 'package:expense_tracker/features/account/presentation/account_controller.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/transaction/domain/transaction_csv.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction.dart';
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
      'transactions_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv',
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
}
