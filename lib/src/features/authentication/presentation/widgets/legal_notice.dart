import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/common_widgets/linked_text.dart';
import 'package:matumizi/src/features/about/domain/app_links.dart';
import 'package:matumizi/src/features/about/presentation/open_link.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// "By continuing, you accept the terms of use and the privacy policy",
/// with both as links. Shown under the sign-in buttons: the stores ask that
/// users can read these before creating an account.
class LegalNotice extends ConsumerWidget {
  const LegalNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    return LinkedText(
      textAlign: TextAlign.center,
      style: context.textStyles.itemMuted,
      sentence: (m) => l10n.legalNotice(m[0], m[1]),
      links: [
        TextLink(
          l10n.legalNoticeTerms,
          () => openLink(context, ref, AppLinks.terms(language)),
        ),
        TextLink(
          l10n.legalNoticePrivacy,
          () => openLink(context, ref, AppLinks.privacy(language)),
        ),
      ],
    );
  }
}
