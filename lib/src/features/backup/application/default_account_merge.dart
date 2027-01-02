import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';

/// A restore after the user deleted their Matumizi account and signed up
/// again: setup created a new default account, and the file holds the old
/// one, under another id. For the user they are the same account, so they
/// become one: the file's account (with its history) stays, and the new
/// one hands over its transactions, transfers, recurring series and
/// opening balance, then goes.
///
/// Restoring the same file again does nothing more: the file's account is
/// then already here. In another currency the amounts can't simply be
/// added: the file's account comes back as an ordinary account instead
/// (one default only).
class DefaultAccountMerge {
  const DefaultAccountMerge({
    required this.keepId,
    required this.dropId,
    required this.openingBalance,
  });

  /// The file's default account, that stays.
  final String keepId;

  /// The default account created here since, merged into [keepId].
  final String dropId;

  /// The opening balance of [dropId], added to the one of [keepId].
  final double openingBalance;

  /// Fields of the records that point to an account.
  static const _accountFields = ['accountId', 'fromAccountId', 'toAccountId'];

  /// [data] (an export's records, by collection) made ready for a restore
  /// next to [accounts], and the merge to do once the records are in (null
  /// when there is nothing to merge).
  static (Map<String, List<Object?>>, DefaultAccountMerge?) prepare(
    Map<String, List<Object?>> data,
    Iterable<Account> accounts,
  ) {
    final current = accounts.where((a) => a.isDefault).firstOrNull;
    final records = data[UserSync.accounts] ?? const [];
    final known = {for (final a in accounts) a.id};
    final fileDefault = records
        .whereType<Map<Object?, Object?>>()
        .where((r) => r['isDefault'] == true && !known.contains(r['id']))
        .firstOrNull;
    final keepId = fileDefault?['id'];
    if (current == null || fileDefault == null || keepId is! String) {
      return (data, null);
    }

    final currency = fileDefault['currency'];
    if (currency is Map && currency['code'] == current.currency.code) {
      return (
        data,
        DefaultAccountMerge(
          keepId: keepId,
          dropId: current.id,
          openingBalance: current.openingBalance,
        ),
      );
    }
    return (
      {
        ...data,
        UserSync.accounts: [
          for (final r in records)
            identical(r, fileDefault)
                ? {...fileDefault, 'isDefault': false}
                : r,
        ],
      },
      null,
    );
  }

  /// [record] pointing to [keepId] instead of [dropId], or null if it
  /// doesn't point to [dropId].
  Json? pointToKept(Json record) {
    if (!_accountFields.any((field) => record[field] == dropId)) return null;
    return {
      for (final MapEntry(:key, :value) in record.entries)
        key: _accountFields.contains(key) && value == dropId ? keepId : value,
    };
  }
}
