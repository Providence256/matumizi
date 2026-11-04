import 'package:expense_tracker/common/widgets/centered_svg_icon.dart';
import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';

class AccountIconWidget extends StatelessWidget {
  const AccountIconWidget({
    super.key,
    required this.selectedIcon,
    this.onSelectedIcon,
    this.selectedColor,
  });
  final String? selectedIcon;
  final Color? selectedColor;
  final ValueChanged<String>? onSelectedIcon;

  void _selectIcon(String iconName) {
    onSelectedIcon?.call(iconName);
  }

  @override
  Widget build(BuildContext context) {
    final allIcons = AppAssets.allAccountIcons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.accountIcon,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Container(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemCount: allIcons.length,
            itemBuilder: (context, index) {
              final iconName = allIcons[index];
              final containerColor =
                  selectedColor ?? Theme.of(context).colorScheme.primary;
              return GestureDetector(
                onTap: () => _selectIcon(iconName),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selectedIcon == iconName
                        ? containerColor
                        : Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: CenteredSvgIcon(
                    iconName: iconName,
                    color: selectedIcon == iconName
                        ? Colors.white
                        : Theme.of(context).colorScheme.primary,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
