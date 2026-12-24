import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/analytics/application/analytics_enabled_controller.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/menu_title.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Settings switch for the anonymous usage statistics. On by default; off
/// means no event leaves the phone.
class UsageStatisticsTile extends ConsumerWidget {
  const UsageStatisticsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final enabled = ref.watch(analyticsEnabledProvider);
    final controller = ref.read(analyticsEnabledProvider.notifier);

    return MenuTile(
      icon: Iconsax.chart_2,
      iconColor: context.menuIcons.privacy,
      title: l10n.usageStatistics,
      subtitle: l10n.usageStatisticsHint,
      onTap: () => controller.set(!enabled),
      trailing: Switch(value: enabled, onChanged: controller.set),
    );
  }
}
