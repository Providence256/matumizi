import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

class TitleWidget extends StatelessWidget {
  const TitleWidget({
    super.key,
    required this.title,
    this.showSeeAllButton = false,
    this.onSeeAll,
  });
  final String title;
  final bool showSeeAllButton;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Flexible: a long title wraps instead of overflowing, e.g. next to
        // a Switch in a MenuTile.
        Flexible(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        showSeeAllButton
            ? InkWell(
                onTap: onSeeAll,
                child: Container(
                  color: Theme.of(context).colorScheme.surface,
                  child: Text(
                    context.l10n.seeAll,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      color: context.palette.neutral,
                      decoration: TextDecoration.underline,
                      decorationColor: context.palette.neutral,
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
