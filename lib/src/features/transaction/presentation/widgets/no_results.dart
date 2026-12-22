import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

class NoTransactionResults extends StatelessWidget {
  const NoTransactionResults({
    super.key,
    required this.canClear,
    required this.onClear,
  });

  final bool canClear;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Icon(Iconsax.search_status, size: 40, color: context.palette.neutral),
          Text(
            canClear
                ? context.l10n.noTransactionsMatch
                : context.l10n.noTransactionsYet,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (canClear)
            TextButton(
              onPressed: onClear,
              child: Text(context.l10n.clearFilters),
            ),
        ],
      ),
    );
  }
}
