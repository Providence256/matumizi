import 'package:matumizi/src/common_widgets/segmented_pill.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/overview_providers.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/chart_style_card.dart';

/// Period (1, 3, 6 or 12 months) and chart style (bars, lines or pie).
/// Applied as soon as chosen; the button just closes the sheet.
class ChartFilterSheet extends ConsumerWidget {
  const ChartFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final period = ref.watch(overviewPeriodProvider);
    final style = ref.watch(chartStyleProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 14,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Iconsax.setting_4, color: primary),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        l10n.overviewDisplay,
                        style: theme.textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.overviewDisplayHint,
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: context.palette.neutral,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            _SheetLabel(l10n.overviewPeriod),
            const SizedBox(height: 10),
            SegmentedPill(
              values: OverviewPeriod.values,
              selected: period,
              label: (option) => l10n.periodMonths(option.months),
              onChanged: (option) =>
                  ref.read(overviewPeriodProvider.notifier).select(option),
            ),
            const SizedBox(height: 26),
            _SheetLabel(l10n.chartType),
            const SizedBox(height: 10),
            Row(
              spacing: 10,
              children: [
                for (final (option, icon, label) in [
                  (ChartStyle.bars, Iconsax.chart_1, l10n.chartBars),
                  (ChartStyle.line, Iconsax.diagram, l10n.chartLines),
                  (ChartStyle.pie, Iconsax.graph, l10n.chartPie),
                ])
                  Expanded(
                    child: ChartStyleCard(
                      icon: icon,
                      label: label,
                      selected: option == style,
                      onTap: () =>
                          ref.read(chartStyleProvider.notifier).select(option),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.apply),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small grey section title of the filter sheet.
class _SheetLabel extends StatelessWidget {
  const _SheetLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall!.copyWith(
        color: context.palette.neutral,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
