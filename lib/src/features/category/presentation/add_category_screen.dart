import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/picker_field.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/features/category/presentation/category_args.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/category/presentation/category_form_controller.dart';
import 'package:matumizi/src/features/category/presentation/category_save_provider.dart';
import 'package:matumizi/src/features/category/presentation/widgets/category_color_modal_sheet.dart';
import 'package:matumizi/src/features/category/presentation/widgets/change_icon_modal.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/transaction_type_selector.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
  CategoryFormController get _formNotifier => ref.read(
    categoryFormProvider(widget.args.category, widget.args.type).notifier,
  );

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

  // The pickers open on the root navigator, above this screen's own
  // navigator (in the transaction flow the screen sits in a nested one):
  // they close with their own context and hand back the choice.
  Future<void> _pickIcon(String current) async {
    final icon = await showCupertinoModalBottomSheet<String>(
      context: context,
      // In front of the bottom navigation bar, not inside the tab.
      useRootNavigator: true,
      builder: (sheetContext) => ChangeIconModal(
        selectedIconName: current,
        onSelectedIcon: (value) => Navigator.of(sheetContext).pop(value),
      ),
    );
    if (icon != null && mounted) _formNotifier.updateCategoryIcon(icon);
  }

  Future<void> _pickColor(Color current) async {
    final color = await showCupertinoModalBottomSheet<Color>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) => CategoryColorModalSheet(
        selectedColor: current,
        onSelectedColor: (value) => Navigator.of(sheetContext).pop(value),
      ),
    );
    if (color != null && mounted) _formNotifier.updateIconColor(color);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(categorySaveProvider, (prev, next) {
      next.showToastOnError(context);
      next.whenOrNull(
        data: (_) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.fillColored,
            title: Text(
              _isEditing
                  ? context.l10n.categoryUpdated
                  : context.l10n.categoryAdded,
            ),
            autoCloseDuration: const Duration(seconds: 5),
            alignment: Alignment.bottomRight,
          );

          // This screen's own navigator: in the transaction flow it goes
          // back to the category list (where the new one now shows) instead
          // of closing the whole picker.
          Navigator.of(context).pop();
        },
      );
    });

    final saveState = ref.watch(categorySaveProvider);
    final formData = ref.watch(
      categoryFormProvider(widget.args.category, widget.args.type),
    );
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
                  tooltip: context.l10n.deleteCategory,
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
                        onPressed: () => Navigator.of(context).pop(true),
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
                        // Nearest navigator: see AddCategoryNavigator.
                        Navigator.of(context).pop();
                      }
                    }
                  },
                  icon: Icon(Iconsax.trash, color: context.palette.danger),
                ),
              ]
            : [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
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
              decoration: InputDecoration(
                labelText: context.l10n.categoryName,
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
              onChanged: (value) => _formNotifier.updateTitle(value),
            ),
            Text(
              context.l10n.categoryIcon,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            PickerField(
              color: selectedColor,
              value: context.l10n.categoryIcon,
              leading: SvgPicture.asset(
                formData.categroyIcon,
                height: 20,
                colorFilter: ColorFilter.mode(selectedColor, BlendMode.srcIn),
              ),
              onTap: () => _pickIcon(formData.categroyIcon),
            ),
            Text(
              context.l10n.categoryColor,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            PickerField(
              color: selectedColor,
              value: context.l10n.categoryColor,
              leading: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selectedColor,
                ),
              ),
              onTap: () => _pickColor(formData.categoryColor),
            ),
            PrimaryButton(
              text: _isEditing
                  ? context.l10n.saveChanges
                  : context.l10n.createCategory,
              isLoading: saveState.isLoading,
              onPressed: () {
                ref
                    .read(categorySaveProvider.notifier)
                    // The form as it is now, not as it was at the last build.
                    .addOrEditCategory(
                      ref.read(
                        categoryFormProvider(
                          widget.args.category,
                          widget.args.type,
                        ),
                      ),
                    );
              },
            ),
          ],
        ),
      ),
    );
  }
}
