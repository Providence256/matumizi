import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/cupertino.dart';

enum CategoryScreenMode { transaction, categoryProfile, budget }

class CategoryArgs {
  final Category? category;
  final TransactionType type;
  final ValueChanged<TransactionType>? onTypeChanged;

  CategoryArgs({this.category, required this.type, this.onTypeChanged});
}
