import 'package:flutter/material.dart';
import 'package:matumizi/src/features/home/presentation/widgets/monthly_budget_card.dart';
import 'package:matumizi/src/features/home/presentation/widgets/savings_goal_card.dart';

/// The month's budget (a purple-to-orange bar) above a savings goal (a
/// ring). Each invites the user to create one when there is none yet.
class BudgetAndGoalCards extends StatelessWidget {
  const BudgetAndGoalCards({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [MonthlyBudgetCard(), SavingsGoalCard()],
    );
  }
}
