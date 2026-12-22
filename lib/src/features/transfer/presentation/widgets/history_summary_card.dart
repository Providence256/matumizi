import 'package:matumizi/src/common_widgets/menu_group.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/transfer/presentation/widgets/transfer_row.dart';

/// The transfers of one day ("Aujourd'hui", "2 décembre 2026") in one
/// rounded group.
class HistorySummaryCard extends StatelessWidget {
  const HistorySummaryCard({
    super.key,
    required this.label,
    required this.transfers,
  });
  final String label;
  final List<Transfer> transfers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: MenuGroup(
        title: label,
        children: [for (final t in transfers) TransferRow(transfer: t)],
      ),
    );
  }
}
