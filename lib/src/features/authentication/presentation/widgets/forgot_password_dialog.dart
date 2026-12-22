import 'package:matumizi/src/features/authentication/presentation/forgot_password_controller.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

/// Asks for the email and sends Firebase's password reset link.
class ForgotPasswordDialog extends ConsumerStatefulWidget {
  const ForgotPasswordDialog({super.key, this.initialEmail = ''});

  /// What was already typed on the sign-in screen.
  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<ForgotPasswordDialog> {
  late final _email = TextEditingController(text: widget.initialEmail.trim());
  final _formKey = GlobalKey<FormState>();
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    // The email is written in the language the app is shown in.
    final language = Localizations.localeOf(context).languageCode;
    setState(() {
      _sending = true;
      _error = null;
    });
    final controller = ref.read(forgotPasswordControllerProvider.notifier);
    final sent = await controller.sendResetEmail(
      _email.text,
      languageCode: language,
    );
    if (!mounted) return;
    final error = ref.read(forgotPasswordControllerProvider).error;
    setState(() {
      _sending = false;
      _sent = sent;
      _error = sent || error == null ? null : errorMessage(error, l10n);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Kept alive while the dialog is open, so its error can be read.
    ref.watch(forgotPasswordControllerProvider);
    final l10n = context.l10n;

    if (_sent) {
      return AlertDialog(
        icon: const Icon(Iconsax.sms_tracking, size: 32),
        title: Text(l10n.resetPasswordTitle),
        // The same message whether or not the account exists.
        content: Text(l10n.resetLinkSent(_email.text.trim())),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.ok),
          ),
        ],
      );
    }

    return AlertDialog(
      title: Text(l10n.resetPasswordTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Text(l10n.resetPasswordText),
            TextFormField(
              controller: _email,
              autofocus: widget.initialEmail.isEmpty,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              decoration: InputDecoration(
                hintText: l10n.enterEmail,
                prefixIcon: const Icon(Iconsax.sms),
                errorText: _error,
                errorMaxLines: 3,
              ),
              validator: (value) {
                final email = (value ?? '').trim();
                if (email.isEmpty) return l10n.enterEmailError;
                if (!email.contains('@')) return l10n.invalidEmailError;
                return null;
              },
              onFieldSubmitted: (_) => _send(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _send,
          child: _sending
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.sendResetLink),
        ),
      ],
    );
  }
}
