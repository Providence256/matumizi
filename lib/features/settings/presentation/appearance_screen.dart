import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/features/settings/data/app_preferences.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Theme (system / light / dark) and language (system / English / French).
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  /// Each language is shown in its own name, so it can be found whatever
  /// the current language is.
  static const _languages = [
    (Locale('en'), 'English'),
    (Locale('fr'), 'Français'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final preferences = ref.watch(appPreferencesProvider);
    final controller = ref.read(appPreferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.appearance,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _Section(l10n.theme),
          RadioGroup<ThemeMode>(
            groupValue: preferences.themeMode,
            onChanged: (mode) => controller.setThemeMode(mode!),
            child: Column(
              children: [
                _option(
                  ThemeMode.system,
                  l10n.themeSystem,
                  Icons.brightness_auto,
                ),
                _option(ThemeMode.light, l10n.themeLight, Icons.light_mode),
                _option(ThemeMode.dark, l10n.themeDark, Icons.dark_mode),
              ],
            ),
          ),
          const Divider(height: 32, color: Colors.grey),
          _Section(l10n.language),
          // A String key: null (system) can't be told apart from "nothing
          // selected" in a RadioGroup.
          RadioGroup<String>(
            groupValue: preferences.locale?.languageCode ?? '',
            onChanged: (code) =>
                controller.setLocale(code!.isEmpty ? null : Locale(code)),
            child: Column(
              children: [
                _option('', l10n.languageSystem, Icons.phone_android),
                for (final (locale, name) in _languages)
                  _option(locale.languageCode, name, Icons.language),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _option<T>(T value, String label, IconData icon) => RadioListTile<T>(
    value: value,
    title: Text(
      label,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
    ),
    secondary: Icon(icon),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1.2,
          color: Colors.grey,
        ),
      ),
    );
  }
}
