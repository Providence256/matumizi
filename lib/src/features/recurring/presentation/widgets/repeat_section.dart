import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/segmented_pill.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// "Repeat" on a new transaction: a card with a switch; once on, it opens
/// on Day | Week | Month | Year and the date of the next one.
class RepeatSection extends StatelessWidget {
  const RepeatSection({
    super.key,
    required this.selected,
    required this.onChanged,
    this.date,
  });

  /// Null is "just this once".
  final RecurrenceFrequency? selected;
  final ValueChanged<RecurrenceFrequency?> onChanged;

  /// The transaction's date, the series' first occurrence (today if none).
  final DateTime? date;

  static const _duration = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final frequency = selected;
    final on = frequency != null;
    final muted = theme.textTheme.labelLarge!.copyWith(
      color: context.palette.textSubtle,
      fontWeight: FontWeight.normal,
    );

    void toggle() => onChanged(on ? null : RecurrenceFrequency.monthly);

    // Same look as the text fields above it: their fill (white in light
    // mode), their border and its rounding.
    final fields = theme.inputDecorationTheme;
    final fieldBorder = fields.enabledBorder;
    final radius = fieldBorder is OutlineInputBorder
        ? fieldBorder.borderRadius
        : BorderRadius.circular(8);

    return Container(
      decoration: BoxDecoration(
        color: fields.fillColor ?? (context.palette.card),
        borderRadius: radius,
        border: Border.fromBorderSide(
          fieldBorder?.borderSide ??
              BorderSide(color: context.palette.outlineIdle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The whole row toggles, not only the switch.
          Semantics(
            toggled: on,
            child: InkWell(
              onTap: toggle,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                child: Row(
                  spacing: 12,
                  children: [
                    AnimatedContainer(
                      duration: _duration,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: on ? primary : primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      // A turn of the arrows when switched on.
                      child: AnimatedRotation(
                        turns: on ? 0.5 : 0,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          Iconsax.repeat,
                          size: 20,
                          color: on ? context.palette.onAccent : primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            l10n.repeat,
                            style: theme.textTheme.titleSmall!.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: _duration,
                            layoutBuilder: (current, previous) => Stack(
                              alignment: Alignment.centerLeft,
                              children: [...previous, ?current],
                            ),
                            child: Text(
                              on ? frequency.label(l10n) : l10n.repeatOff,
                              key: ValueKey(frequency),
                              style: on
                                  ? muted.copyWith(
                                      color: primary,
                                      fontWeight: FontWeight.w600,
                                    )
                                  : muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(value: on, onChanged: (_) => toggle()),
                  ],
                ),
              ),
            ),
          ),
          // Opens when switched on.
          AnimatedSize(
            duration: _duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !on
                ? const SizedBox(width: double.infinity)
                : FadeSlideIn(
                    offset: 8,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          SegmentedPill(
                            values: RecurrenceFrequency.values,
                            selected: frequency,
                            label: (f) => f.shortLabel(l10n),
                            onChanged: onChanged,
                          ),
                          Row(
                            spacing: 6,
                            children: [
                              Icon(
                                Iconsax.calendar_1,
                                size: 16,
                                color: context.palette.textSubtle,
                              ),
                              Expanded(
                                child: Text(
                                  l10n.nextOn(
                                    DateFormat.yMMMd().format(
                                      RecurringTransaction.stepFrom(
                                        date ?? clock.now(),
                                        frequency,
                                        1,
                                      ),
                                    ),
                                  ),
                                  style: muted.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(l10n.repeatHint, style: muted),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
