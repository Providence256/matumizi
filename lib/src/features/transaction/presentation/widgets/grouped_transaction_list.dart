import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/features/home/presentation/widgets/transaction_tile.dart';
import 'package:matumizi/src/features/transaction/domain/transaction_filter.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:intl/intl.dart';

// ── Results ─────────────────────────────────────────────────────────────────

/// The transactions by day, newest first: each day is a header and one card
/// holding its transactions.
class GroupedTransactionList extends StatelessWidget {
  const GroupedTransactionList({super.key, required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final groups = groupByDay(transactions);

    // Built lazily, one day at a time.
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        // The first screenful cascades in; later days just appear.
        return FadeSlideIn(
          index: index,
          child: DaySection(day: group.day, transactions: group.transactions),
        );
      },
    );
  }
}

/// A day's header, then its transactions in one card.
class DaySection extends StatelessWidget {
  const DaySection({super.key, required this.day, required this.transactions});

  final DateTime day;
  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DayHeader(day: day),
        // Its rows (and the swipe-to-delete background) clipped to the
        // rounded corners, under the border.
        OutlinedSurface(
          color: context.palette.card,
          radius: context.shapes.card,
          side: BorderSide(color: context.palette.cardBorder),
          child: Column(
            children: [
              for (final (i, transaction) in transactions.indexed) ...[
                if (i > 0) const RowDivider(),
                TransactionTile(
                  transaction: transaction,
                  showTime: true,
                  grouped: true,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The line between two rows of a day: it starts under the texts, past the
/// category badge, like the system lists.
class RowDivider extends StatelessWidget {
  const RowDivider({super.key});

  /// Row padding (14) + badge (44) + gap (12).
  static const indent = 70.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.card,
      child: Divider(
        height: 1,
        thickness: 1,
        indent: indent,
        color: context.palette.hairline,
      ),
    );
  }
}

/// "Today", "Yesterday", or the day in full: "Tuesday, October 21".
class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.day});

  final DateTime day;

  String _label(AppLocalizations l10n) {
    final now = clock.now();
    // UTC calendar dates: a daylight-saving change can't shift the count.
    final difference = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    if (difference == 0) return l10n.today;
    if (difference == 1) return l10n.yesterday;
    // Locale-aware: "Tuesday, October 21" / "mardi 21 octobre".
    final label = day.year == now.year
        ? DateFormat.MMMMEEEEd().format(day)
        : DateFormat.yMMMMEEEEd().format(day);
    // French dates start lower case ("mardi"); a header starts upper case.
    return label[0].toUpperCase() + label.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10, left: 4),
      child: Semantics(
        header: true,
        child: Text(
          _label(context.l10n),
          style: context.textStyles.itemMuted.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
