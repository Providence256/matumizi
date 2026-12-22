import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_controller.dart';
import 'package:matumizi/src/features/authentication/presentation/widgets/forgot_password_dialog.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/authentication/presentation/widgets/app_logo_badge.dart';
import 'package:matumizi/src/features/authentication/presentation/widgets/legal_notice.dart';
import 'package:matumizi/src/features/authentication/presentation/widgets/or_divider.dart';
import 'package:matumizi/src/features/authentication/presentation/widgets/social_sign_in_buttons.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  /// Sign in to an existing account, or create a new one. Kept separate so
  /// a mistyped email can't silently create a second account.
  bool _isSignUp = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String get email => _emailController.text.trim();
  String get password => _passwordController.text;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final controller = ref.read(authControllerProvider.notifier);
      await controller.submit(
        email,
        password,
        isSignUp: _isSignUp,
        name: _isSignUp ? _nameController.text.trim() : null,
        // The confirmation email is written in the app's language.
        languageCode: Localizations.localeOf(context).languageCode,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      authControllerProvider,
      (_, next) => next.showToastOnError(context),
    );

    final state = ref.watch(authControllerProvider);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              const AppLogoBadge(),
              const SizedBox(height: 20),
              Text(
                _isSignUp ? context.l10n.createAccount : context.l10n.signIn,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 6),
              Text(
                _isSignUp
                    ? context.l10n.authSignUpHint
                    : context.l10n.authSignInHint,
                textAlign: TextAlign.center,
                style: context.textStyles.subtitle,
              ),
              const SizedBox(height: 32),
              // Form
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    // Only when creating an account: shown on the profile.
                    if (_isSignUp) ...[
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(
                          hintText: context.l10n.enterFullName,
                          prefixIcon: const Icon(Iconsax.user),
                        ),
                        validator: (value) => (value ?? '').trim().isEmpty
                            ? context.l10n.enterNameError
                            : null,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: 20),
                    ],
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        hintText: context.l10n.enterEmail,
                        prefixIcon: const Icon(Iconsax.sms),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return context.l10n.enterEmailError;
                        }
                        if (!value.contains('@')) {
                          return context.l10n.invalidEmailError;
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      autocorrect: false,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: context.l10n.enterPassword,
                        prefixIcon: const Icon(Iconsax.lock),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? context.l10n.showPassword
                              : context.l10n.hidePassword,
                          icon: Icon(
                            _obscurePassword ? Iconsax.eye_slash : Iconsax.eye,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return context.l10n.enterPasswordError;
                        }
                        if (value.length < 6) {
                          return context.l10n.passwordTooShort;
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      autocorrect: false,
                    ),

                    if (_isSignUp)
                      const SizedBox(height: 20)
                    else
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: state.isLoading
                              ? null
                              : () => showDialog<void>(
                                  context: context,
                                  builder: (_) =>
                                      ForgotPasswordDialog(initialEmail: email),
                                ),
                          child: Text(context.l10n.forgotPassword),
                        ),
                      ),

                    // Sign In Button
                    PrimaryButton(
                      onPressed: state.isLoading ? null : _submit,
                      isLoading: state.isLoading,
                      text: _isSignUp
                          ? context.l10n.createAccount
                          : context.l10n.signIn,
                    ),
                    Center(
                      child: TextButton(
                        onPressed: state.isLoading
                            ? null
                            : () => setState(() => _isSignUp = !_isSignUp),
                        child: Text(
                          _isSignUp
                              ? context.l10n.haveAccount
                              : context.l10n.noAccount,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const OrDivider(),

              const SizedBox(height: 20),

              SocialSignInButtons(
                onGoogle: state.isLoading
                    ? null
                    : ref
                          .read(authControllerProvider.notifier)
                          .signInWithGoogle,
              ),
              const SizedBox(height: 24),
              const LegalNotice(),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
