import 'package:expense_tracker/common/widgets/primary_button.dart';
import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/features/authentication/presentation/auth_controller.dart';
import 'package:expense_tracker/features/authentication/presentation/widgets/forgot_password_dialog.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';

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
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final appleBackground = dark ? Colors.white : Colors.black;
    final appleForeground = dark ? Colors.black : Colors.white;
    ref.listen(authControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) {
        toastification.show(
          type: ToastificationType.error,
          style: ToastificationStyle.fillColored,
          title: Text(errorMessage(next.error!, context.l10n)),
          autoCloseDuration: const Duration(seconds: 4),
          alignment: Alignment.bottomRight,
        );
      }
    });

    final state = ref.watch(authControllerProvider);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Text(
                _isSignUp ? context.l10n.createAccount : context.l10n.signIn,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 40),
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
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                      ),
                      decoration: InputDecoration(
                        hintText: context.l10n.enterEmail,
                        hintStyle: Theme.of(context).textTheme.titleSmall,
                        prefixIcon: const Icon(Iconsax.sms),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        errorStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                      ),
                      decoration: InputDecoration(
                        hintText: context.l10n.enterPassword,
                        hintStyle: Theme.of(context).textTheme.titleSmall,
                        prefixIcon: const Icon(Iconsax.lock),
                        suffixIcon: IconButton(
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
                        errorStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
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

              // Divider
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      context.l10n.or,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Social Sign In Buttons
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Handle Google sign in
                  },
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  icon: Image.asset(
                    AppAssets.googleLogo,
                    height: 20,
                    width: 20,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.g_mobiledata, size: 32);
                    },
                  ),
                  label: Text(
                    context.l10n.continueWithGoogle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Handle Apple sign in
                  },
                  // Apple's style: black button in light mode, white in dark
                  // mode (the label was black on black there).
                  style: OutlinedButton.styleFrom(
                    backgroundColor: appleBackground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: appleBackground),
                  ),
                  icon: Icon(Icons.apple, color: appleForeground, size: 28),
                  label: Text(
                    context.l10n.continueWithApple,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge!.copyWith(color: appleForeground),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
