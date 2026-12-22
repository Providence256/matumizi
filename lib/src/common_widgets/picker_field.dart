import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/theme/text_field_theme.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';

/// A field that opens a picker (category, account, date, icon, colour):
/// the same box as the text fields, with a coloured badge on the left, the
/// value (or [placeholder] in the hint style) and a chevron.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.leading,
    required this.color,
    required this.onTap,
    this.value,
    this.subtitle,
    this.placeholder,
  });

  /// Icon or picture, drawn in [color] on a soft tint of it.
  final Widget leading;
  final Color color;
  final VoidCallback onTap;

  /// Null shows [placeholder].
  final String? value;

  /// A second line under the value, e.g. an account's balance.
  final String? subtitle;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fields = theme.inputDecorationTheme;
    final palette = context.palette;
    final muted = palette.textMuted;
    final enabled = fields.enabledBorder?.borderSide;

    return PressableScale(
      scale: 0.98,
      child: OutlinedSurface(
        // The text fields' resting fill, border and corners.
        color: fields.fillColor ?? theme.colorScheme.surface,
        radius: TextFieldTheme.radius,
        side: enabled ?? BorderSide(color: theme.colorScheme.outline),
        child: InkWell(
          onTap: () {
            // Otherwise a text field gets the focus back when the picker
            // closes, and its keyboard hides the Save button.
            FocusManager.instance.primaryFocus?.unfocus();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.fieldTint(color),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(color: color, size: 20),
                    child: leading,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.centerLeft,
                          children: [...previous, ?current],
                        ),
                        child: Text(
                          value ?? placeholder ?? '',
                          key: ValueKey(value),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: value == null
                              ? fields.hintStyle
                              : theme.textTheme.bodyLarge,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: muted,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(Iconsax.arrow_down_1, size: 18, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
