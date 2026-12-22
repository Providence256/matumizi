import 'package:matumizi/src/features/category/presentation/category_args.dart';
import 'package:matumizi/src/features/category/presentation/add_category_screen.dart';
import 'package:matumizi/src/features/category/presentation/select_category_screen.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';

/// The pages of [AddCategoryNavigator].
class AddCategoryRoutes {
  static const selectCategory = 'select-category';
  static const addCategory = 'add-category';
}

/// Choosing a category for a transaction, and creating one on the way,
/// inside a single sheet: its own small [Navigator], which go_router does
/// not know. Its screens therefore go back with `Navigator.of(context)`
/// (the nearest navigator, this one), never `context.pop()`, which would
/// close go_router's page under the sheet instead.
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
            case AddCategoryRoutes.selectCategory:
              return const SelectCategoryScreen();
            case AddCategoryRoutes.addCategory:
              return AddCategoryScreen(args: CategoryArgs(type: type));

            default:
              throw StateError('No route defined for ${settings.name}');
          }
        },
      ),
    );
  }
}
