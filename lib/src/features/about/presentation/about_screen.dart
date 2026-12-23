import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/linked_text.dart';
import 'package:matumizi/src/common_widgets/menu_group.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/features/about/data/app_version.dart';
import 'package:matumizi/src/features/about/domain/app_links.dart';
import 'package:matumizi/src/features/about/presentation/open_link.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/menu_title.dart';
import 'package:matumizi/src/features/review/application/review_service.dart';
import 'package:flutter/foundation.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// Version, legal pages, support and licences (Profile > About).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final version = ref.watch(appVersionProvider).value;
    final review = ref.watch(reviewServiceProvider);
    final canRate =
        review?.canOpenStoreListing(
          isIOS: defaultTargetPlatform == TargetPlatform.iOS,
        ) ??
        false;

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.aboutTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            _AppIdentity(version: version),
            MenuGroup(
              children: [
                MenuTile(
                  icon: Iconsax.shield_tick,
                  iconColor: context.menuIcons.privacy,
                  title: l10n.privacyPolicy,
                  onTap: () =>
                      openLink(context, ref, AppLinks.privacy(language)),
                ),
                MenuTile(
                  icon: Iconsax.document_text,
                  iconColor: context.menuIcons.terms,
                  title: l10n.termsOfUse,
                  onTap: () => openLink(context, ref, AppLinks.terms(language)),
                ),
                MenuTile(
                  icon: Iconsax.sms,
                  iconColor: context.menuIcons.support,
                  title: l10n.contactSupport,
                  onTap: () => openLink(
                    context,
                    ref,
                    AppLinks.supportMail(
                      l10n.supportEmailSubject(version ?? ''),
                    ),
                  ),
                ),
                if (canRate)
                  MenuTile(
                    icon: Iconsax.star,
                    iconColor: context.menuIcons.rateApp,
                    title: l10n.rateApp,
                    onTap: review!.openStoreListing,
                  ),
                MenuTile(
                  icon: Iconsax.code,
                  iconColor: context.menuIcons.licenses,
                  title: l10n.licenses,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Matumizi',
                    applicationVersion: version,
                    applicationLegalese: '© ${AppLinks.publisher}',
                  ),
                ),
              ],
            ),
            LinkedText(
              textAlign: TextAlign.center,
              style: context.textStyles.itemMuted,
              sentence: (m) => l10n.ratesCredit(m[0]),
              links: [
                TextLink(
                  'Rates By Exchange Rate API',
                  () => openLink(context, ref, AppLinks.ratesSource),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Only in a build made to check Crashlytics
/// (`--dart-define=CRASH_TEST=true`): a long press on the version throws,
/// and the report must reach the Firebase console.
const _crashTest = bool.fromEnvironment('CRASH_TEST');

void _crash() => throw StateError('Crashlytics test crash');

/// Logo, name, version and publisher at the top of the About screen.
class _AppIdentity extends StatelessWidget {
  const _AppIdentity({required this.version});

  final String? version;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4,
      children: [
        Image.asset(AppAssets.appLogo, width: 72, height: 72),
        const SizedBox(height: 8),
        Text('Matumizi', style: Theme.of(context).textTheme.headlineSmall),
        // Empty until the version is read: keeps the layout from jumping.
        GestureDetector(
          onLongPress: _crashTest ? _crash : null,
          child: Text(
            version == null ? '' : context.l10n.appVersion(version!),
            style: context.textStyles.itemMuted,
          ),
        ),
        Text(AppLinks.publisher, style: context.textStyles.itemMuted),
      ],
    );
  }
}
