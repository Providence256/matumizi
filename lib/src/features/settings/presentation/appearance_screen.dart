import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/features/settings/application/app_preferences_controller.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/utils/large_text.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/settings/presentation/widgets/appearance_section.dart';
import 'package:matumizi/src/features/settings/presentation/widgets/theme_card.dart';
import 'package:matumizi/src/features/settings/presentation/widgets/language_row.dart';

/// Theme (system / light / dark) as three previews of the app, and language
/// (system / English / French) as a grouped list.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  /// Each language is shown in its own name, so it can be found whatever
  /// the current language is.
  static const _languages = [
    (Locale('en'), 'English', 'EN'),
    (Locale('fr'), 'Français', 'FR'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final preferences = ref.watch(appPreferencesProvider);
    final controller = ref.read(appPreferencesProvider.notifier);
    final languageCode = preferences.locale?.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.appearance,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          FadeSlideIn(child: AppearanceSectionTitle(l10n.theme)),
          const SizedBox(height: 12),
          FadeSlideIn(
            index: 1,
            child: Builder(
              builder: (context) {
                final cards = [
                  for (final (mode, label, icon) in [
                    (ThemeMode.system, l10n.themeSystem, Iconsax.mobile),
                    (ThemeMode.light, l10n.themeLight, Iconsax.sun_1),
                    (ThemeMode.dark, l10n.themeDark, Iconsax.moon),
                  ])
                    ThemeCard(
                      mode: mode,
                      label: label,
                      icon: icon,
                      selected: preferences.themeMode == mode,
                      onTap: () => controller.setThemeMode(mode),
                    ),
                ];
                // Large text: one under the other, or the words would be
                // cut in the narrow cards.
                if (context.hasLargeText) {
                  return Column(spacing: 12, children: cards);
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [for (final card in cards) Expanded(child: card)],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          FadeSlideIn(index: 2, child: AppearanceSectionTitle(l10n.language)),
          const SizedBox(height: 12),
          FadeSlideIn(
            index: 3,
            child: AppearanceGroup(
              children: [
                LanguageRow(
                  badge: const Icon(Iconsax.mobile, size: 18),
                  label: l10n.languageSystem,
                  selected: languageCode == null,
                  onTap: () => controller.setLocale(null),
                ),
                for (final (locale, name, code) in _languages)
                  LanguageRow(
                    badge: Text(code, style: context.textStyles.codeBadge),
                    label: name,
                    selected: languageCode == locale.languageCode,
                    onTap: () => controller.setLocale(locale),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
