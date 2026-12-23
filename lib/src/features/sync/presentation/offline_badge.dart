import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/sync/application/connection_status.dart';
import 'package:matumizi/src/localization/l10n.dart';

/// A small "Offline" pill while the cloud can't be reached. Everything
/// still works: changes wait on the phone. A tap says so in full; screen
/// readers announce it when it appears.
class OfflineBadge extends ConsumerWidget {
  const OfflineBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Unknown yet (or no sync): online.
    final offline = ref.watch(isOnlineProvider).value == false;
    final animate = !MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: animate ? const Duration(milliseconds: 250) : Duration.zero,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: child),
      ),
      child: offline ? const _Pill() : const SizedBox.shrink(),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      label: l10n.offlineExplained,
      excludeSemantics: true,
      child: Tooltip(
        message: l10n.offlineExplained,
        triggerMode: TooltipTriggerMode.tap,
        showDuration: const Duration(seconds: 5),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: scheme.inverseSurface,
            shape: const StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(
                  Iconsax.cloud_cross,
                  size: 16,
                  color: scheme.onInverseSurface,
                ),
                Text(
                  l10n.offlineBadge,
                  style: Theme.of(context).textTheme.labelLarge!.copyWith(
                    color: scheme.onInverseSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
