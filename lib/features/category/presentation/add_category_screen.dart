import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/custom_dialog.dart';
import 'package:expense_tracker/common/widgets/primary_button.dart';
import 'package:expense_tracker/features/category/domain/category_args.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/category/presentation/category_form_controller.dart';
import 'package:expense_tracker/features/category/presentation/category_save_provider.dart';
import 'package:expense_tracker/features/category/presentation/widgets/category_color_modal_sheet.dart';
import 'package:expense_tracker/features/category/presentation/widgets/change_icon_modal.dart';
import 'package:expense_tracker/features/settings/data/app_preferences.dart';
import 'package:expense_tracker/features/transaction/presentation/widgets/transaction_type_selector.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:toastification/toastification.dart';

class AddCategoryScreen extends ConsumerStatefulWidget {
  const AddCategoryScreen({super.key, required this.args});
  final CategoryArgs args;
  @override
  ConsumerState<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends ConsumerState<AddCategoryScreen> {
  final _controller = TextEditingController();
  late TransactionType _selectedType;

  bool get _isEditing => widget.args.category != null;
  CategoryFormController get _formNotifier =>
      ref.read(categoryFormProvider(widget.args.category).notifier);

  @override
  void initState() {
    super.initState();
    _selectedType = widget.args.type;
    if (_isEditing) {
      // context.l10n can't be read in initState.
      _controller.text = widget.args.category!.displayTitle(
        ref.read(appLocalizationsProvider),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(categorySaveProvider, (prev, next) {
      next.when(
        data: (_) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.fillColored,
            title: Text(
              _isEditing
                  ? context.l10n.categoryUpdated
                  : context.l10n.categoryAdded,
            ),
            autoCloseDuration: Duration(seconds: 5),
            alignment: Alignment.bottomRight,
          );

          context.pop();
        },
        error: (e, _) {
          toastification.show(
            type: ToastificationType.error,
            style: ToastificationStyle.fillColored,
            title: Text(errorMessage(e, context.l10n)),
            autoCloseDuration: Duration(seconds: 3),
            alignment: Alignment.bottomRight,
          );
        },
        loading: () {},
      );
    });

    final saveState = ref.watch(categorySaveProvider);
    final formData = ref.watch(categoryFormProvider(widget.args.category));
    final selectedColor = formData.categoryColor;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          _isEditing ? context.l10n.editCategory : context.l10n.createCategory,
          style: Theme.of(context).textTheme.headlineSmall,
        ),

        actions: _isEditing
            ? [
                IconButton(
                  onPressed: () async {
                    // Read before the awaits: the screen may be gone by then.
                    final l10n = context.l10n;
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => CustomAlertDialog(
                        title: context.l10n.deleteCategory,
                        subTitle: context.l10n.deleteCategoryMessage(
                          widget.args.category?.displayTitle(context.l10n) ??
                              '',
                        ),
                        icon: Iconsax.trash,
                        actionTitle: context.l10n.delete,
                        onPressed: () => context.pop(true),
                      ),
                    );

                    if (confirm == true) {
                      try {
                        await ref
                            .read(categorySaveProvider.notifier)
                            .deleteCategory(widget.args.category!);
                      } on CategoryInUseException catch (e) {
                        toastification.show(
                          type: ToastificationType.error,
                          style: ToastificationStyle.fillColored,
                          title: Text(errorMessage(e, l10n)),
                          autoCloseDuration: const Duration(seconds: 4),
                          alignment: Alignment.bottomRight,
                        );
                        return;
                      }
                      if (context.mounted) {
                        context.pop();
                      }
                    }
                  },
                  icon: Icon(Iconsax.trash, color: Colors.red),
                ),
              ]
            : [],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.transactionType,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TransactionTypeSelector(
              value: _selectedType,
              onChanged: (value) {
                setState(() => _selectedType = value);
                widget.args.onTypeChanged?.call(value);
                _formNotifier.updateType(value);
              },
            ),
            Text(
              context.l10n.categoryName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextField(
              textInputAction: TextInputAction.next,
              controller: _controller,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
              decoration: InputDecoration(
                labelText: context.l10n.categoryName,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                errorStyle: TextStyle(fontSize: 12),
              ),
              onChanged: (value) => _formNotifier.updateTitle(value),
            ),
            Text(
              context.l10n.categoryIcon,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            IconBorderContainer(
              onTap: () async {
                showCupertinoModalBottomSheet(
                  context: context,
                  builder: (ctx) {
                    return ChangeIconModal(
                      selectedIconName: formData.categroyIcon,
                      onSelectedIcon: (value) {
                        _formNotifier.updateCategoryIcon(value);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                );
              },
              title: context.l10n.categoryIcon,
              titleColor: Theme.of(context).colorScheme.onSurface,
              child: SvgPicture.asset(
                formData.categroyIcon,
                height: 25,
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(selectedColor, BlendMode.srcIn),
              ),
            ),
            Text(
              context.l10n.categoryColor,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            IconBorderContainer(
              title: context.l10n.categoryColor,
              titleColor: Theme.of(context).colorScheme.onSurface,
              onTap: () {
                showCupertinoModalBottomSheet(
                  context: context,
                  builder: (ctx) {
                    return CategoryColorModalSheet(
                      selectedColor: formData.categoryColor,
                      onSelectedColor: (value) {
                        _formNotifier.updateIconColor(value);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                );
              },
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selectedColor,
                ),
              ),
            ),
            PrimaryButton(
              text: _isEditing
                  ? context.l10n.saveChanges
                  : context.l10n.createCategory,
              isLoading: saveState.isLoading,
              onPressed: () {
                ref
                    .read(categorySaveProvider.notifier)
                    .addOrEditCategory(formData);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class IconBorderContainer extends StatelessWidget {
  const IconBorderContainer({
    super.key,
    required this.child,
    required this.title,
    required this.onTap,
    required this.titleColor,
  });

  final Widget child;
  final String title;
  final VoidCallback onTap;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          spacing: 10,
          children: [
            child,
            Expanded(
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall!.copyWith(color: titleColor),
              ),
            ),
            Icon(
              Iconsax.arrow_down_1,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
