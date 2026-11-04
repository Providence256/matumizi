import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/goals/domain/savings_goal.dart';
import 'package:expense_tracker/models/color_adapter.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:hive/hive.dart';

/// The adapters of goals and debts, for tests using in-memory boxes.
void registerAdapters() {
  void register<T>(TypeAdapter<T> adapter) {
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter<T>(adapter);
    }
  }

  register(SavingsGoalAdapter());
  register(GoalContributionAdapter());
  register(DebtAdapter());
  register(DebtPaymentAdapter());
  register(CurrencyAdapter());
  register(ColorAdapter());
}
