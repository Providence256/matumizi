// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

import 'package:matumizi/src/features/transaction/domain/transaction.dart';

class Category {
  const Category({
    required this.id,
    required this.title,
    required this.iconName,
    required this.iconColor,
    required this.categoryType,
  });

  factory Category.create({
    required String title,
    required String iconName,
    required Color iconColor,
    required TransactionType categoryType,
  }) {
    final id = const Uuid().v1();

    return Category(
      id: id,
      title: title,
      iconName: iconName,
      iconColor: iconColor,
      categoryType: categoryType,
    );
  }

  final String id;
  final String title;
  final String iconName;
  final Color iconColor;
  final TransactionType categoryType;

  @override
  String toString() {
    return 'Category(id: $id, title: $title, iconName: $iconName, iconiconColor: $iconColor, categorycategoryType: $categoryType)';
  }

  @override
  bool operator ==(covariant Category other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.iconName == iconName &&
        other.iconColor == iconColor &&
        other.categoryType == categoryType;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        iconName.hashCode ^
        iconColor.hashCode ^
        categoryType.hashCode;
  }
}
