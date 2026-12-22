import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/choice_feedback.dart';
import 'package:matumizi/src/common_widgets/centered_svg_icon.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
        padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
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
  late String _selected = widget.selectedIconName;
  bool _choosing = false;

  Future<void> _select(String icon) async {
    // A second tap during the pause would close the sheet twice.
    if (_choosing) return;
    _choosing = true;
    setState(() => _selected = icon);
    await confirmChoice(context);
    if (mounted) widget.onSelectedICon?.call(icon);
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: AppAssets.allCategoriesICons.length,
      itemBuilder: (context, index) {
        final iconName = AppAssets.allCategoriesICons[index];
        return SelectCategoryIcon(
          iconName: iconName,
          isSelected: _selected == iconName,
          onPressed: () => _select(iconName),
        );
      },
    );
  }
}

/// One icon of the picker: presses in, and fills with the brand colour when
/// chosen.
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
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: PressableScale(
        scale: 0.85,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? scheme.primary : scheme.primaryContainer,
            ),
            child: CenteredSvgIcon(
              iconName: iconName,
              color: isSelected ? context.palette.onAccent : scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
