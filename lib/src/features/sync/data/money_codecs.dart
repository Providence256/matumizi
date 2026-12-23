import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';

final accountCodec = SyncCodec<Account>(
  idOf: (a) => a.id,
  // The balance is not synced: each device rebuilds it from the opening
  // balance and the transactions, so concurrent edits can't overwrite it.
  encode: (a) => {
    'id': a.id,
    'name': a.name,
    'currency': currencyJson(a.currency),
    'openingBalance': a.openingBalance,
    'iconName': a.iconName,
    'iconColor': a.iconColor.toARGB32(),
    'isDefault': a.isDefault,
  },
  decode: (json) {
    final opening = jsonDouble(json['openingBalance']);
    return Account(
      id: json['id'] as String,
      name: json['name'] as String,
      currency: currencyFromJson(json['currency']),
      balance: opening,
      openingBalance: opening,
      iconName: json['iconName'] as String,
      iconColor: Color((json['iconColor'] as num).toInt()),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  },
  keepLocal: (remote, local) => remote.copyWith(balance: local.balance),
);

final categoryCodec = SyncCodec<Category>(
  idOf: (c) => c.id,
  encode: (c) => {
    'id': c.id,
    'title': c.title,
    'iconName': c.iconName,
    'iconColor': c.iconColor.toARGB32(),
    'categoryType': c.categoryType.name,
  },
  decode: (json) => Category(
    id: json['id'] as String,
    title: json['title'] as String,
    iconName: json['iconName'] as String,
    iconColor: Color((json['iconColor'] as num).toInt()),
    categoryType: TransactionType.values.byName(json['categoryType'] as String),
  ),
);

/// Photos of a transaction saved by an older version (no `images` field):
/// the ones on this phone are kept.
final List<String> _imagesNotInCloud = List.unmodifiable(<String>[]);

/// Receipt photos: their paths go with the transaction, the files through
/// Storage (AttachmentSync). Paths from older versions (absolute) stay on
/// their phone; paths from the cloud are checked before any use.
List<String> _syncedImages(List<String> images) =>
    images.where(AttachmentRepository.isSyncable).toList();

final transactionCodec = SyncCodec<Transaction>(
  idOf: (t) => t.id,
  encode: (t) => {
    'id': t.id,
    'images': _syncedImages(t.images),
    'comment': t.comment,
    'categoryId': t.categoryId,
    'type': t.type.name,
    'date': t.date.millisecondsSinceEpoch,
    'accountId': t.accountId,
    'accountCurrency': currencyJson(t.accountCurrency),
    'transactionCurrency': t.transactionCurrency == null
        ? null
        : currencyJson(t.transactionCurrency!),
    'amountInAccountCurr': t.amountInAccountCurr,
    'amountInTransactionCurr': t.amountInTransactionCurr,
    'recurringId': t.recurringId,
  },
  decode: (json) => Transaction(
    id: json['id'] as String,
    comment: json['comment'] as String?,
    categoryId: json['categoryId'] as String,
    type: TransactionType.values.byName(json['type'] as String),
    date: jsonDate(json['date']),
    accountId: json['accountId'] as String,
    accountCurrency: currencyFromJson(json['accountCurrency']),
    transactionCurrency: currencyFromJsonOrNull(json['transactionCurrency']),
    amountInAccountCurr: jsonDouble(json['amountInAccountCurr']),
    amountInTransactionCurr: jsonDoubleOrNull(json['amountInTransactionCurr']),
    recurringId: json['recurringId'] as String?,
    images: json['images'] is List
        ? _syncedImages((json['images'] as List).whereType<String>().toList())
        : _imagesNotInCloud,
  ),
  keepLocal: (remote, local) => Transaction(
    id: remote.id,
    comment: remote.comment,
    categoryId: remote.categoryId,
    images: identical(remote.images, _imagesNotInCloud)
        ? local.images
        : [
            ...remote.images,
            ...local.images.where((i) => !AttachmentRepository.isSyncable(i)),
          ],
    type: remote.type,
    date: remote.date,
    accountId: remote.accountId,
    accountCurrency: remote.accountCurrency,
    transactionCurrency: remote.transactionCurrency,
    amountInAccountCurr: remote.amountInAccountCurr,
    amountInTransactionCurr: remote.amountInTransactionCurr,
    recurringId: remote.recurringId,
  ),
);

final transferCodec = SyncCodec<Transfer>(
  idOf: (t) => t.id,
  encode: (t) => {
    'id': t.id,
    'fromAccountId': t.fromAccountId,
    'toAccountId': t.toAccountId,
    'fromCurrency': currencyJson(t.fromCurrency),
    'toCurrency': currencyJson(t.toCurrency),
    'amountFrom': t.amountFrom,
    'amountTo': t.amountTo,
    'date': t.date.millisecondsSinceEpoch,
    'comment': t.comment,
  },
  decode: (json) => Transfer(
    id: json['id'] as String,
    fromAccountId: json['fromAccountId'] as String,
    toAccountId: json['toAccountId'] as String,
    fromCurrency: currencyFromJson(json['fromCurrency']),
    toCurrency: currencyFromJson(json['toCurrency']),
    amountFrom: jsonDouble(json['amountFrom']),
    amountTo: jsonDouble(json['amountTo']),
    date: jsonDate(json['date']),
    comment: json['comment'] as String?,
  ),
);

final budgetCodec = SyncCodec<Budget>(
  idOf: (b) => b.id,
  encode: (b) => {
    'id': b.id,
    'name': b.name,
    'amount': b.amount,
    'currency': currencyJson(b.currency),
    'period': b.period.name,
    'categoryIds': b.categoryIds,
    'createdAt': b.createdAt.millisecondsSinceEpoch,
  },
  decode: (json) => Budget(
    id: json['id'] as String,
    name: json['name'] as String,
    amount: jsonDouble(json['amount']),
    currency: currencyFromJson(json['currency']),
    period: BudgetPeriod.values.byName(json['period'] as String),
    categoryIds: (json['categoryIds'] as List).cast<String>(),
    createdAt: jsonDate(json['createdAt']),
  ),
);
