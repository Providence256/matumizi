// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:expense_tracker/core/domain/app_error.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:flutter/material.dart';

import 'package:expense_tracker/models/transaction.dart';

class CategoryFormState {
  CategoryFormState({
    this.id,
    required this.type,
    this.title,
    required this.categroyIcon,
    required this.categoryColor,
  });

  final String? id;
  final TransactionType type;
  final String? title;
  final String categroyIcon;
  final Color categoryColor;

  CategoryFormState copyWith({
    String? id,
    TransactionType? type,
    String? title,
    String? categroyIcon,
    Color? categoryColor,
  }) {
    return CategoryFormState(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      categroyIcon: categroyIcon ?? this.categroyIcon,
      categoryColor: categoryColor ?? this.categoryColor,
    );
  }

  Category toCategory(String id) {
    if (!isValid) {
      throw StateError('Cannot create a category from invalid form data');
    }

    return Category(
      id: id,
      title: title!,
      iconName: categroyIcon,
      iconColor: categoryColor,
      categoryType: type,
    );
  }

  bool get isValid => validationError == null;

  AppError? get validationError {
    if (title == null || title!.trim().isEmpty) return AppError.nameRequired;

    return null;
  }
}
