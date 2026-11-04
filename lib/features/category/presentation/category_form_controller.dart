import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/features/category/domain/category_form_state.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

class CategoryFormController extends StateNotifier<CategoryFormState> {
  CategoryFormController()
    : super(
        CategoryFormState(
          type: TransactionType.expense,
          categroyIcon: AppAssets.airplane,
          categoryColor: AppColors.primaryColor,
        ),
      );

  CategoryFormController.fromState(super.initialState);

  void updateType(TransactionType type) {
    state = state.copyWith(type: type);
  }

  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  void updateCategoryIcon(String icon) {
    state = state.copyWith(categroyIcon: icon);
  }

  void updateIconColor(Color color) {
    state = state.copyWith(categoryColor: color);
  }

  void reset() {
    state = CategoryFormState(
      type: TransactionType.expense,
      categroyIcon: AppAssets.airplane,
      categoryColor: AppColors.primaryColor,
    );
  }
}

final categoryFormProvider = StateNotifierProvider.autoDispose
    .family<CategoryFormController, CategoryFormState, Category?>((
      ref,
      category,
    ) {
      if (category != null) {
        return CategoryFormController.fromState(
          CategoryFormState(
            id: category.id,
            title: category.title,
            type: category.categoryType,
            categroyIcon: category.iconName,
            categoryColor: category.iconColor,
          ),
        );
      }

      return CategoryFormController();
    });
