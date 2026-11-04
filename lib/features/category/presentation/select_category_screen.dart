import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/presentation/widgets/add_category_navigator.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_controller.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/category_grid.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class SelectCategoryScreen extends ConsumerWidget {
  const SelectCategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formData = ref.watch(transactionsFormProvider);
    final categoriesList = ref.watch(categoriesListProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.close),
        ),
        title: AppBarTitle(
          context.l10n.selectCategory,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          spacing: 15,
          children: [
            TextFormField(
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
              decoration: InputDecoration(
                labelText: context.l10n.searchCategories,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                prefixIcon: Icon(Iconsax.search_normal, size: 18),
              ),
            ),
            categoriesList.when(
              data: (categories) {
                return CategoryGrid(
                  categories: categories
                      .where(
                        (cat) => cat.categoryType == formData.transactionType,
                      )
                      .toList(),
                  selectedCategory: formData.category,
                  onCreateTap: () => Navigator.of(
                    context,
                  ).pushNamed(AddCataegoryRoutes.addCategory),
                  onCategorySelect: (category) {
                    ref
                        .read(transactionsFormProvider.notifier)
                        .updateCategory(category);

                    context.pop();
                  },
                );
              },
              error: (e, st) =>
                  Center(child: Text(errorMessage(e, context.l10n))),
              loading: () => const SkeletonGrid(),
            ),
          ],
        ),
      ),
    );
  }
}
