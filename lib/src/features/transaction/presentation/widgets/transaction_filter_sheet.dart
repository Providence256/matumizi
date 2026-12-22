import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/category_card.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class FilterOption {
  const FilterOption(
    this.id,
    this.label, {
    required this.iconName,
    required this.color,
    this.section,
  });

  final String id;
  final String label;
  final String iconName;
  final Color color;

  /// Options with a section are shown under its title ("Expenses"), in the
  /// order the sections first appear.
  final String? section;
}

/// Multiple choice in a bottom sheet: a grid of icons, like the category
/// picker of the transaction form. An empty selection means "all".
Future<Set<String>?> pickManyInSheet(
  BuildContext context, {
  required String title,
  required List<FilterOption> options,
  required Set<String> selected,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    // In front of the bottom navigation bar, not inside the tab.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) =>
        MultiPickSheet(title: title, options: options, selected: selected),
  );
}

class MultiPickSheet extends StatefulWidget {
  const MultiPickSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<FilterOption> options;
  final Set<String> selected;

  @override
  State<MultiPickSheet> createState() => _MultiPickSheetState();
}

class _MultiPickSheetState extends State<MultiPickSheet> {
  late final _picked = {...widget.selected};

  void _toggle(String id) => setState(
    () => _picked.contains(id) ? _picked.remove(id) : _picked.add(id),
  );

  @override
  Widget build(BuildContext context) {
    // Sections in order of appearance; null: no title.
    final sections = <String?, List<FilterOption>>{};
    for (final option in widget.options) {
      (sections[option.section] ??= []).add(option);
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilterSheetTitle(widget.title, count: _picked.length),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                children: [
                  for (final MapEntry(key: section, value: options)
                      in sections.entries) ...[
                    if (section != null) FilterSectionTitle(section),
                    FilterOptionGrid(
                      options: options,
                      picked: _picked,
                      onToggle: _toggle,
                    ),
                  ],
                ],
              ),
            ),
            FilterSheetActions(
              onAll: () => Navigator.of(context).pop(<String>{}),
              onApply: () => Navigator.of(context).pop(_picked),
            ),
          ],
        ),
      ),
    );
  }
}

/// The options of a section, four to a row: tinted icons, filled with their
/// colour when picked.
class FilterOptionGrid extends StatelessWidget {
  const FilterOptionGrid({
    super.key,
    required this.options,
    required this.picked,
    required this.onToggle,
  });

  final List<FilterOption> options;
  final Set<String> picked;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 8,
        // Icon + two lines of label, whatever the text size (as in
        // CategoryGrid).
        mainAxisExtent:
            CategoryCard.iconSize +
            4 +
            MediaQuery.textScalerOf(context).scale(CategoryCard.labelFontSize) *
                1.5 *
                2,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        return CategoryCard(
          iconName: option.iconName,
          color: option.color,
          label: option.label,
          isSelected: picked.contains(option.id),
          onTap: () => onToggle(option.id),
        );
      },
    );
  }
}

/// "Expenses", "Income": above a group of options.
class FilterSectionTitle extends StatelessWidget {
  const FilterSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Semantics(
        header: true,
        child: Text(title, style: context.textStyles.groupLabel),
      ),
    );
  }
}

/// "All" clears the filter, "Apply" keeps the picked options.
class FilterSheetActions extends StatelessWidget {
  const FilterSheetActions({
    super.key,
    required this.onAll,
    required this.onApply,
  });

  final VoidCallback onAll;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onAll,
                child: Text(context.l10n.all),
              ),
            ),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: onApply,
                child: Text(context.l10n.apply),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sheet's title, with the number of picked options when there are any.
class FilterSheetTitle extends StatelessWidget {
  const FilterSheetTitle(this.title, {super.key, this.count = 0});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        spacing: 10,
        children: [
          Flexible(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (count > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
              decoration: BoxDecoration(
                color: palette.brand,
                borderRadius: BorderRadius.circular(context.shapes.badge),
              ),
              child: Text(
                '$count',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge!.copyWith(color: palette.onAccent),
              ),
            ),
        ],
      ),
    );
  }
}

/// Single choice in a bottom sheet. Returns a record so that choosing a
/// null value ("All types") can be told apart from dismissing the sheet.
Future<(T,)?> pickOneInSheet<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T selected,
}) {
  return showModalBottomSheet<(T,)>(
    context: context,
    // In front of the bottom navigation bar, not inside the tab.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilterSheetTitle(title),
          for (final (value, label) in options)
            ListTile(
              title: Text(label),
              trailing: value == selected
                  ? Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              onTap: () => Navigator.of(context).pop((value,)),
            ),
        ],
      ),
    ),
  );
}
