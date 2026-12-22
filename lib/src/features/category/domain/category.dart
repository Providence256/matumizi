// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:matumizi/src/features/transaction/domain/transaction.dart';

part 'category.g.dart';

@HiveType(typeId: 1)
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

  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String iconName;
  @HiveField(3)
  final Color iconColor;
  @HiveField(4)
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
