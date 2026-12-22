import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/centered_svg_icon.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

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
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: allIcons.length,
            itemBuilder: (context, index) {
              final iconName = allIcons[index];
              final containerColor =
                  selectedColor ?? Theme.of(context).colorScheme.primary;
              final selected = selectedIcon == iconName;
              // Tinted in the account's colour; filled with it when chosen.
              return PressableScale(
                scale: 0.9,
                child: GestureDetector(
                  onTap: () => _selectIcon(iconName),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: selected
                          ? containerColor
                          : context.palette.tint(containerColor, Tint.pick),
                    ),
                    child: CenteredSvgIcon(
                      iconName: iconName,
                      color: selected
                          ? context.palette.onAccent
                          : containerColor,
                    ),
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
