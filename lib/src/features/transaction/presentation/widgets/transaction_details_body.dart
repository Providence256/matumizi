import 'package:matumizi/src/utils/time_of_day_x.dart';
import 'package:matumizi/src/common_widgets/menu_group.dart';
import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'dart:io';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/photo_viewer.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class TransactionDetailsBody extends ConsumerWidget {
  const TransactionDetailsBody({super.key, required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final t = transaction;
    final category = ref.watch(categoryByIdProvider(t.categoryId));
    final account = ref.watch(accountByIdProvider(t.accountId));
    final storage = ref.watch(attachmentRepositoryProvider);
    final isIncome = t.type == TransactionType.income;
    final amountColor = isIncome
        ? context.palette.income
        : context.palette.expense;
    final iconColor = (category?.iconColor ?? context.palette.neutral).readable(
      context,
    );
    final foreign = t.transactionCurrency;
    final hasTime = t.date.hasTimeOfDay;
    final photos = [for (final path in t.images) storage.resolve(path)];
    final comment = t.comment?.trim() ?? '';

    final showOriginal =
        foreign != null &&
        t.amountInTransactionCurr != null &&
        foreign.code != t.accountCurrency.code;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      children: [
        // The category, the amount and the type, on a soft wash of the
        // category's colour.
        FadeSlideIn(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.palette.tint(iconColor, Tint.field),
                  context.palette.tint(iconColor, Tint.faint),
                ],
              ),
              border: Border.all(color: iconColor.withValues(alpha: 0.18)),
            ),
            child: Column(
              spacing: 8,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: category == null
                      ? Icon(
                          Iconsax.category,
                          size: 32,
                          color: context.palette.onAccent,
                        )
                      : SvgPicture.asset(
                          category.iconName,
                          height: 32,
                          colorFilter: ColorFilter.mode(
                            context.palette.onAccent,
                            BlendMode.srcIn,
                          ),
                        ),
                ),
                const SizedBox(height: 2),
                Text(
                  category?.displayTitle(l10n) ?? '',
                  textAlign: TextAlign.center,
                  style: context.textStyles.itemTitleLarge,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${isIncome ? '+' : '-'} '
                    '${MoneyFormat.format(t.amountInAccountCurr, t.accountCurrency)}',
                    style: theme.textTheme.headlineMedium!.copyWith(
                      color: isIncome ? amountColor : null,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (showOriginal)
                  Text(
                    '${l10n.originalAmount} : '
                    '${MoneyFormat.format(t.amountInTransactionCurr!, foreign)}',
                    textAlign: TextAlign.center,
                    style: context.textStyles.itemMuted,
                  ),
                ItemPill(
                  text: isIncome ? l10n.incomeLabel : l10n.expenseLabel,
                  color: amountColor,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _InfoCard(
          rows: [
            // The type is the pill of the header.
            _InfoRow(
              icon: Iconsax.calendar_1,
              label: l10n.date,
              value: [
                DateFormat.yMMMMEEEEd().format(t.date),
                if (hasTime) DateFormat.Hm().format(t.date),
              ].join(' · '),
            ),
            _InfoRow(
              icon: Iconsax.wallet_3,
              label: l10n.account,
              value: account?.name ?? l10n.deletedAccount,
            ),
            if (t.recurringId != null)
              _InfoRow(
                icon: Iconsax.repeat,
                label: l10n.recurringBadge,
                value: l10n.fromRecurring,
              ),
            if (comment.isNotEmpty)
              _InfoRow(
                icon: Iconsax.note_1,
                label: l10n.comment,
                value: comment,
              ),
          ],
        ),
        if (photos.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l10n.photos, style: context.textStyles.itemTitle),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var i = 0; i < photos.length; i++)
                Semantics(
                  button: true,
                  label: l10n.photoCounter(i + 1, photos.length),
                  child: GestureDetector(
                    // A see-through overlay over the page, not a go_router
                    // page: pushed on the navigator directly.
                    onTap: () => Navigator.of(
                      context,
                    ).push(PhotoViewer.route(photos: photos, initialIndex: i)),
                    child: Hero(
                      tag: photos[i],
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        // Attachments stay on the phone that added them.
                        child: File(photos[i]).existsSync()
                            ? Image.file(
                                File(photos[i]),
                                fit: BoxFit.cover,
                                // Small decode for a thumbnail.
                                cacheWidth: 300,
                                errorBuilder: (_, _, _) => const MissingPhoto(),
                              )
                            : const MissingPhoto(),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The facts of the transaction in one rounded box (like the menus).
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(index: 1, child: MenuGroup(children: rows));
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: context.palette.tint(primary, Tint.soft),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: primary),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(label, style: context.textStyles.itemMuted),
                Text(value, style: context.textStyles.detailValue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
