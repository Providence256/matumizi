import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/cupertino.dart';

class CategoryArgs {
  final Category? category;
  final TransactionType type;
  final ValueChanged<TransactionType>? onTypeChanged;

  CategoryArgs({this.category, required this.type, this.onTypeChanged});
}
