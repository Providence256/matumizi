# Theme

Everything the app looks like comes from `AppTheme.lightTheme` and
`AppTheme.darkTheme`. Widgets never test the brightness and never write a
colour, a font size or a radius themselves: they read the theme.

| File | What it holds | In a widget |
| --- | --- | --- |
| `app_colors.dart` | The raw colours. Only the theme reads them (exceptions below). | — |
| `app_palette.dart` | Colours by role, light and dark (`card`, `income`, `textMuted`…), plus `tint(color, Tint.x)` for soft fills. | `context.palette` |
| `app_text_styles.dart` | Text styles beyond the `TextTheme` (hero cards, amounts, labels). Built from the final text theme. | `context.textStyles` |
| `app_shapes.dart` | Corner radii (`card`, `field`, `pill`, `badge`…). | `context.shapes` |
| `app_spacing.dart` | The spacing scale (`xs` 4 to `xl` 24, `screen`). | `context.spacing` |
| `app_menu_colors.dart` | The icon colour of each Profile and Settings entry. | `context.menuIcons` |
| `theme_x.dart` | The `context.*` shortcuts above. Import this one file. | — |
| `app_theme.dart`, `app_text_theme.dart`, `text_field_theme.dart`, `app_elevated_button.dart` | `ThemeData` and the component themes. | `Theme.of(context)` |
| `picker_theme.dart` | Dialogs and the date and time pickers: card corners, the accent (orange) on what is selected. The `calendar_date_picker2` dialogs take the corners and colour from their call (`borderRadius`, `dialogBackgroundColor`). | `Theme.of(context)` |

To add a token: add the field to the extension (constructor, light and dark
values, `copyWith`, `lerp`), then use it through `context.*`. A bare
`MaterialApp` (widget tests) gets the light or dark defaults.

## What stays hard-coded

Check: `grep -rnE "Colors\.|Color\(0x|Brightness\.dark|fontSize:" lib/src/features lib/src/common_widgets`
only finds these.

- **Colours the user chooses**, which are data, not theme: `AppColors.allColors`
  (account and category colours, and the default one in
  `category_form_controller.dart`) and `AppColors.goalColors` (goals).
- **`default_categories.dart`**: the colours of the starter categories, saved
  with them.
- **Brand colours** (the Apple button, the Google logo): they follow the
  brands' rules. The Apple button reads `palette.appleButton`, black in light
  mode and white in dark, as Apple requires.

`lib/src/utils/readable_color.dart` reads the brightness on purpose: it
lightens a colour the user chose so it stays readable in dark mode.

## Checks

- `test/theme/contrast_test.dart`: text on its background is at least 4.5:1.
  The pairs still below it are listed there (skipped, with their ratio).
- `test_regression/`: screenshots of every screen in light and dark, compared
  with a reference set (see the comment at the top of the file).
  `components_golden_test.dart` does the same for the pickers and dialogs,
  which the screens don't open.
