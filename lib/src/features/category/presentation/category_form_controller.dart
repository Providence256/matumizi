import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/features/category/presentation/category_form_state.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'category_form_controller.g.dart';

/// The add / edit category form. Keyed by the category being edited, or
/// null for a new one, and by the type a new one starts with (the type of
/// the transaction it is created from).
@Riverpod(name: 'categoryFormProvider')
class CategoryFormController extends _$CategoryFormController {
  @override
  CategoryFormState build(Category? category, TransactionType type) {
    if (category == null) return _empty(type);
    return CategoryFormState(
      id: category.id,
      title: category.title,
      type: category.categoryType,
      categroyIcon: category.iconName,
      categoryColor: category.iconColor,
    );
  }

  static CategoryFormState _empty(TransactionType type) => CategoryFormState(
    type: type,
    categroyIcon: AppAssets.airplane,
    // The first colour of the picker (user data, not theme).
    categoryColor: AppColors.allColors.first,
  );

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
    state = _empty(type);
  }
}
