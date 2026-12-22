import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

class BudgetFormData {
  BudgetFormData({
    this.id,
    this.name = '',
    this.amount,
    this.currency,
    this.period = BudgetPeriod.monthly,
    this.categoryIds = const [],
    this.createdAt,
  });

  factory BudgetFormData.fromBudget(Budget budget) => BudgetFormData(
    id: budget.id,
    name: budget.name,
    amount: budget.amount,
    currency: budget.currency,
    period: budget.period,
    categoryIds: budget.categoryIds,
    createdAt: budget.createdAt,
  );

  final String? id;
  final String name;
  final double? amount;
  final Currency? currency;
  final BudgetPeriod period;
  final List<String> categoryIds;
  final DateTime? createdAt;

  BudgetFormData copyWith({
    String? name,
    double? amount,
    Currency? currency,
    BudgetPeriod? period,
    List<String>? categoryIds,
  }) {
    return BudgetFormData(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      period: period ?? this.period,
      categoryIds: categoryIds ?? this.categoryIds,
      createdAt: createdAt,
    );
  }

  bool get isValid => validationError == null;

  AppException? get validationError {
    if (name.trim().isEmpty) return AppException.budgetNameRequired;
    if (amount == null || amount! < 0.01) {
      return AppException.amountMin;
    }
    if (amount! > 100000000) return AppException.amountMax;
    if (currency == null) return AppException.currencyRequired;
    return null;
  }

  Budget toBudget(String id, {required DateTime now}) {
    if (!isValid) {
      throw StateError('Cannot create budget from invalid form data');
    }
    return Budget(
      id: id,
      name: name.trim(),
      amount: amount!,
      currency: currency!,
      period: period,
      categoryIds: categoryIds,
      createdAt: createdAt ?? now,
    );
  }
}
