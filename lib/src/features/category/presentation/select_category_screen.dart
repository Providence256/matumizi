import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/utils/search_text.dart';
import 'package:matumizi/src/features/category/presentation/widgets/add_category_navigator.dart';
import 'package:matumizi/src/features/transaction/presentation/transaction_controller.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/category_grid.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class SelectCategoryScreen extends ConsumerStatefulWidget {
  const SelectCategoryScreen({super.key});

  @override
  ConsumerState<SelectCategoryScreen> createState() =>
      _SelectCategoryScreenState();
}

class _SelectCategoryScreenState extends ConsumerState<SelectCategoryScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Matches the name shown, or the starting category's name in any
  /// language ("Courses" finds "Groceries"), ignoring case and accents.
  bool _matches(Category category) =>
      matchesSearch(category.displayTitle(context.l10n), _query) ||
      matchesSearch(category.searchableTitle(), _query);

  @override
  Widget build(BuildContext context) {
    final formData = ref.watch(transactionsFormProvider);
    final categoriesList = ref.watch(categoriesListProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.close,
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close),
        ),
        title: AppBarTitle(
          context.l10n.selectCategory,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 15,
          children: [
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                labelText: context.l10n.searchCategories,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                prefixIcon: const Icon(Iconsax.search_normal, size: 18),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.clearSearch,
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
            categoriesList.when(
              data: (categories) {
                final shown = categories
                    .where(
                      (cat) =>
                          cat.categoryType == formData.transactionType &&
                          _matches(cat),
                    )
                    .toList();
                final grid = CategoryGrid(
                  categories: shown,
                  selectedCategory: formData.category,
                  // Inside the sheet's own navigator (AddCategoryNavigator).
                  onCreateTap: () => Navigator.of(
                    context,
                  ).pushNamed(AddCategoryRoutes.addCategory),
                  onCategorySelect: (category) {
                    ref
                        .read(transactionsFormProvider.notifier)
                        .updateCategory(category);

                    context.pop();
                  },
                );
                if (shown.isNotEmpty || _query.trim().isEmpty) return grid;
                // Nothing matches: say so, and still offer to create it.
                return Column(
                  spacing: 16,
                  children: [
                    Text(
                      context.l10n.noCategoriesMatch,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    grid,
                  ],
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
