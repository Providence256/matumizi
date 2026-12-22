import 'package:matumizi/src/utils/time_of_day_x.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:matumizi/src/features/transfer/presentation/widgets/transfer_detail_sheet.dart';

/// From → to, then the time (and note) beside the amount sent (and the
/// amount received, in another currency). Every part shrinks or ends with "…" rather than
/// running off the right edge.
class TransferRow extends ConsumerWidget {
  const TransferRow({super.key, required this.transfer});
  final Transfer transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sameCurrency = transfer.fromCurrency.code == transfer.toCurrency.code;
    final muted = context.textStyles.itemMuted;
    final comment = transfer.comment?.trim() ?? '';
    final nameStyle = context.textStyles.itemTitleSmall;

    return InkWell(
      onTap: () => _showDetail(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            _RouteAvatars(
              fromId: transfer.fromAccountId,
              toId: transfer.toAccountId,
            ),
            // Names on the whole width; the amount on the line below, so a
            // large one never squeezes them.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  // Each name gets its share of the width, then "…".
                  Row(
                    spacing: 4,
                    children: [
                      Flexible(
                        child: Text(
                          transferAccountName(
                            ref,
                            l10n,
                            transfer.fromAccountId,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: nameStyle,
                        ),
                      ),
                      Icon(Iconsax.arrow_right_1, size: 14, color: muted.color),
                      Flexible(
                        child: Text(
                          transferAccountName(ref, l10n, transfer.toAccountId),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: nameStyle,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: Text(
                          [
                            if (transfer.date.hasTimeOfDay)
                              DateFormat.Hm().format(transfer.date),
                            if (comment.isNotEmpty) comment,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      ),
                      // At most half the line; a large amount shrinks.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            MoneyFormat.format(
                              transfer.amountFrom,
                              transfer.fromCurrency,
                            ),
                            style: context.textStyles.itemAmountSmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Received in another currency.
                  if (!sameCurrency)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      spacing: 4,
                      children: [
                        Icon(
                          Iconsax.arrow_right_1,
                          size: 12,
                          color: muted.color,
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              MoneyFormat.format(
                                transfer.amountTo,
                                transfer.toCurrency,
                              ),
                              style: muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      // In front of the bottom navigation bar, not inside the tab.
      useRootNavigator: true,
      // See-through: the sheet draws its own rounded card.
      backgroundColor: Theme.of(
        context,
      ).colorScheme.surface.withValues(alpha: 0),
      isScrollControlled: true,
      builder: (_) => TransferDetailSheet(transfer: transfer),
    );
  }
}

/// The two accounts' icons in their colours, the second overlapping the
/// first: where the money went, at a glance.
class _RouteAvatars extends ConsumerWidget {
  const _RouteAvatars({required this.fromId, required this.toId});

  final String fromId;
  final String toId;

  static const _size = 34.0;

  Widget _avatar(BuildContext context, Account? account, Color ring) {
    final color = account == null
        ? context.palette.neutral
        : account.iconColor.readable(context);
    return Container(
      width: _size,
      height: _size,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 2.5),
      ),
      child: account == null
          ? Icon(
              Iconsax.wallet_remove,
              size: 14,
              color: context.palette.onAccent,
            )
          : SvgPicture.asset(
              account.iconName,
              colorFilter: ColorFilter.mode(
                context.palette.onAccent,
                BlendMode.srcIn,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The ring matches the group's background, cutting the overlap.
    final ring = context.palette.card;
    return SizedBox(
      width: 54,
      height: 46,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: _avatar(
              context,
              ref.watch(accountByIdProvider(fromId)),
              ring,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: _avatar(context, ref.watch(accountByIdProvider(toId)), ring),
          ),
        ],
      ),
    );
  }
}

/// Current name of the account, which may have been renamed or deleted
/// since the transfer was made.
String transferAccountName(
  WidgetRef ref,
  AppLocalizations l10n,
  String accountId,
) => ref.watch(accountByIdProvider(accountId))?.name ?? l10n.deletedAccount;
