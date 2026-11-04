import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_args.dart';
import 'package:expense_tracker/features/transaction/presentation/transaction_type_provider.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/category_grid.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/transaction_type_selector.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typeTrans = ref.watch(transactionTypeProvider);
    final categoriesList = ref.watch(categoriesListProvider);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.categoriesTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          spacing: 20,
          children: [
            TransactionTypeSelector(
              value: typeTrans,
              onChanged: (type) => ref
                  .read(transactionTypeProvider.notifier)
                  .toggleTransactionType(type),
            ),

            categoriesList.when(
              data: (categories) {
                return CategoryGrid(
                  categories: categories
                      .where((cat) => cat.categoryType == typeTrans)
                      .toList(),
                  onCategorySelect: (category) {
                    context.pushNamed(
                      AppRoute.addCategory.name,
                      extra: CategoryArgs(type: typeTrans, category: category),
                    );
                  },
                  onCreateTap: () {
                    context.pushNamed(
                      AppRoute.addCategory.name,
                      extra: CategoryArgs(type: typeTrans),
                    );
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
