import 'package:expense_tracker/common/widgets/dialog_actions.dart';
import 'package:expense_tracker/features/authentication/application/account_deletion.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';

/// Explains what is deleted and asks for the password, and says when the
/// account is gone. Deleting the account signs the user out, and the
/// router then closes this dialog together with the Settings screen.
class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  ConsumerState<DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _deleting = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    if (_password.text.isEmpty) {
      setState(() => _error = l10n.enterPasswordError);
      return;
    }
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await ref.read(accountDeletionProvider).delete(password: _password.text);
      toastification.show(
        type: ToastificationType.success,
        style: ToastificationStyle.fillColored,
        title: Text(l10n.accountDeleted),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.bottomRight,
      );
      // Usually already closed by the sign-out; popping a route the router
      // has removed would pop the sign-in screen instead (black screen).
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _deleting = false;
          _error = errorMessage(e, l10n);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final danger = Theme.of(context).colorScheme.error;

    return AlertDialog(
      icon: Icon(Iconsax.warning_2, color: danger, size: 32),
      title: Text(l10n.deleteMyAccount),
      // Scrolls when the keyboard leaves too little room.
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(l10n.deleteAccountWarning),
          TextField(
            controller: _password,
            obscureText: _obscure,
            enabled: !_deleting,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              hintText: l10n.confirmWithPassword,
              // The French hint is long: on two lines rather than cut.
              hintMaxLines: 2,
              prefixIcon: const Icon(Iconsax.lock),
              errorText: _error,
              errorMaxLines: 3,
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Iconsax.eye_slash : Iconsax.eye),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            onSubmitted: (_) => _delete(),
          ),
        ],
      ),
      actions: [
        DialogActions(
          cancelLabel: l10n.cancel,
          onCancel: _deleting ? null : () => Navigator.of(context).pop(false),
          confirmLabel: l10n.deleteForever,
          onConfirm: _deleting ? null : _delete,
          confirmColor: danger,
          confirmChild: _deleting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : null,
        ),
      ],
    );
  }
}
