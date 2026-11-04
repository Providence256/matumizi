import 'package:expense_tracker/features/category/domain/category_args.dart';
import 'package:expense_tracker/features/category/presentation/add_category_screen.dart';
import 'package:expense_tracker/features/category/presentation/select_category_screen.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';

class AddCataegoryRoutes {
  static const selectCategory = 'select-category';
  static const addCategory = 'add-category';
  static const selectIcon = 'select-icon';
  static const selectColor = 'select-color';
}

class AddCategoryNavigator extends StatelessWidget {
  const AddCategoryNavigator({
    super.key,
    required this.initialRoute,
    required this.type,
  });
  final String initialRoute;
  final TransactionType type;
  @override
  Widget build(BuildContext context) {
    return Navigator(
      initialRoute: initialRoute,
      onGenerateRoute: (settings) => MaterialPageRoute(
        builder: (context) {
          switch (settings.name) {
            case AddCataegoryRoutes.selectCategory:
              return SelectCategoryScreen();
            case AddCataegoryRoutes.addCategory:
              return AddCategoryScreen(args: CategoryArgs(type: type));

            default:
              throw StateError('No route defined for ${settings.name}');
          }
        },
      ),
    );
  }
}
