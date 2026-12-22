import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/localization/l10n.dart';

/// An app bar with a search button: tapped, the search field grows out of
/// it, from the right, over the title, and the magnifier turns into a
/// close button. Closing (the cross, or the system back) clears the
/// search. The keyboard opens with the field.
class SearchAppBar extends StatefulWidget implements PreferredSizeWidget {
  const SearchAppBar({
    super.key,
    required this.title,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final TextEditingController controller;

  /// Called with the new text, and with '' when the search closes.
  final ValueChanged<String> onChanged;

  static const duration = Duration(milliseconds: 280);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<SearchAppBar> createState() => _SearchAppBarState();
}

class _SearchAppBarState extends State<SearchAppBar> {
  bool _searching = false;

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() => _searching = !_searching);
    if (!_searching && widget.controller.text.isNotEmpty) {
      widget.controller.clear();
      widget.onChanged('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion(context)
        ? Duration.zero
        : SearchAppBar.duration;
    final title = Text(
      widget.title,
      key: const ValueKey('title'),
      style: Theme.of(context).textTheme.headlineSmall,
    );
    final field = TextField(
      key: const ValueKey('search'),
      controller: widget.controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Iconsax.search_normal, size: 18),
      ),
    );

    return PopScope(
      // Back closes the search first, then leaves the screen.
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toggle();
      },
      child: AppBar(
        title: AnimatedSwitcher(
          duration: duration,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          // Both stay right-aligned while they cross: the field seems to
          // come out of the button.
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.centerEnd,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: child.key == const ValueKey('search')
                ? SizeTransition(
                    sizeFactor: animation,
                    axis: Axis.horizontal,
                    alignment: AlignmentDirectional.centerEnd,
                    child: child,
                  )
                : child,
          ),
          child: _searching
              ? field
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: title,
                ),
        ),
        actions: [
          IconButton(
            tooltip: _searching
                ? context.l10n.clearSearch
                : MaterialLocalizations.of(context).searchFieldLabel,
            onPressed: _toggle,
            icon: AnimatedSwitcher(
              duration: duration,
              // The magnifier spins into a cross, and back.
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween<double>(begin: 0.5, end: 1).animate(animation),
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: _searching
                  ? const Icon(Icons.close, key: ValueKey('close'))
                  : const Icon(Iconsax.search_normal, key: ValueKey('open')),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
