import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/presentation/verify_email_controller.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:toastification/toastification.dart';

/// Shown after sign-up (and to any email account not verified yet) until
/// the link sent by email is opened. The router keeps the user here.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  /// Wait between two emails: Firebase refuses them when sent too fast.
  static const resendDelay = Duration(seconds: 60);

  /// How often the screen asks Firebase whether the link was opened, so
  /// the app moves on by itself, even when the email is read on a computer.
  static const pollInterval = Duration(seconds: 4);

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  Timer? _timer;
  Timer? _poll;
  late final AppLifecycleListener _lifecycle;

  /// A check is running: the next poll waits for it.
  bool _checking = false;

  /// Seconds before "Resend" works. The first email was just sent at
  /// sign-up, so the screen opens with the wait already running.
  int _wait = VerifyEmailScreen.resendDelay.inSeconds;

  @override
  void initState() {
    super.initState();
    _startWait();
    // The link is opened in the mail app: check as soon as the user is back.
    _lifecycle = AppLifecycleListener(onResume: () => _check(silent: true));
    _poll = Timer.periodic(VerifyEmailScreen.pollInterval, (_) {
      // Only while the app is on screen: no network use in the background.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) {
        _check(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _poll?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _startWait() {
    _timer?.cancel();
    setState(() => _wait = VerifyEmailScreen.resendDelay.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _wait--);
      if (_wait <= 0) timer.cancel();
    });
  }

  Future<void> _resend(String email) async {
    final l10n = context.l10n;
    final controller = ref.read(verifyEmailControllerProvider.notifier);
    final sent = await controller.resend(
      languageCode: Localizations.localeOf(context).languageCode,
    );
    if (!mounted || !sent) return;
    _startWait();
    _toast(l10n.verifyEmailSent(email), ToastificationType.success);
  }

  Future<void> _check({bool silent = false}) async {
    if (_checking && silent) return;
    _checking = true;
    final l10n = context.l10n;
    final controller = ref.read(verifyEmailControllerProvider.notifier);
    final verified = await controller.check(silent: silent);
    _checking = false;
    if (!mounted) return;
    if (verified) {
      _poll?.cancel();
      // The redirect now lets the user in (see appRedirect).
      GoRouter.maybeOf(context)?.refresh();
    } else if (!silent && !ref.read(verifyEmailControllerProvider).hasError) {
      _toast(l10n.verifyEmailNotYet, ToastificationType.info);
    }
  }

  void _toast(String message, ToastificationType type) {
    toastification.show(
      type: type,
      style: ToastificationStyle.fillColored,
      title: Text(message),
      autoCloseDuration: const Duration(seconds: 4),
      alignment: Alignment.bottomRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      verifyEmailControllerProvider,
      (_, next) => next.showToastOnError(context),
    );
    final busy = ref.watch(verifyEmailControllerProvider).isLoading;
    final email = ref.watch(authRepositoryProvider).currentUser?.email ?? '';
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const MailBadge(),
                const SizedBox(height: 24),
                Text(
                  l10n.verifyEmailTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.verifyEmailMessage(email),
                  textAlign: TextAlign.center,
                  style: context.textStyles.subtitle,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.verifyEmailSpamHint,
                  textAlign: TextAlign.center,
                  style: context.textStyles.itemMuted,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  text: l10n.verifyEmailDone,
                  isLoading: busy,
                  onPressed: busy ? null : _check,
                ),
                const SizedBox(height: 12),
                ResendButton(
                  wait: _wait,
                  onPressed: busy ? null : () => _resend(email),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : ref
                            .read(verifyEmailControllerProvider.notifier)
                            .signOut,
                  child: Text(l10n.verifyEmailOtherAddress),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The envelope at the top of the screen.
class MailBadge extends StatelessWidget {
  const MailBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: palette.brand.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(Iconsax.sms_tracking, size: 40, color: palette.brand),
    );
  }
}

/// "Resend the email", disabled with a countdown during [wait] seconds.
class ResendButton extends StatelessWidget {
  const ResendButton({super.key, required this.wait, this.onPressed});

  final int wait;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final waiting = wait > 0;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: waiting ? null : onPressed,
        icon: const Icon(Iconsax.refresh, size: 18),
        label: Text(
          waiting ? l10n.verifyEmailResendIn(wait) : l10n.verifyEmailResend,
        ),
      ),
    );
  }
}
