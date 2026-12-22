import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/utils/local_storage/adapters/color_adapter.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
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
