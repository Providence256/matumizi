import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/home/presentation/widgets/transaction_tile.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({super.key, required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) => FadeSlideIn(
        index: index,
        child: TransactionTile(transaction: transactions[index]),
      ),
    );
  }
}
