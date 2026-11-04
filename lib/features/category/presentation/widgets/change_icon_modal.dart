import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/centered_svg_icon.dart';
import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChangeIconModal extends ConsumerWidget {
  const ChangeIconModal({
    super.key,
    required this.selectedIconName,
    required this.onSelectedIcon,
  });
  final String selectedIconName;
  final ValueChanged<String> onSelectedIcon;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          context.l10n.selectIcon,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Container(
        padding: EdgeInsets.only(bottom: 20, left: 20, right: 20),
        child: SelectIconGrid(
          selectedIconName: selectedIconName,
          onSelectedICon: onSelectedIcon,
        ),
      ),
    );
  }
}

class SelectIconGrid extends ConsumerStatefulWidget {
  const SelectIconGrid({
    super.key,
    required this.selectedIconName,
    this.onSelectedICon,
  });

  final String selectedIconName;
  final ValueChanged<String>? onSelectedICon;

  @override
  ConsumerState<SelectIconGrid> createState() => _SelectIconGridState();
}

class _SelectIconGridState extends ConsumerState<SelectIconGrid> {
  void _select(String selectedIcon) {
    widget.onSelectedICon?.call(selectedIcon);
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: AppAssets.allCategoriesICons.length,
      itemBuilder: (context, index) {
        final iconName = AppAssets.allCategoriesICons[index];
        return SelectCategoryIcon(
          iconName: iconName,
          isSelected: widget.selectedIconName == iconName,
          onPressed: () => _select(iconName),
        );
      },
    );
  }
}

class SelectCategoryIcon extends StatelessWidget {
  const SelectCategoryIcon({
    super.key,
    required this.iconName,
    required this.isSelected,
    this.onPressed,
  });

  final String iconName;
  final bool isSelected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.primaryContainer,
        ),
        child: CenteredSvgIcon(
          iconName: iconName,
          color: isSelected
              ? Colors.white
              : Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
