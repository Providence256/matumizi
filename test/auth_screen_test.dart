import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'helpers/l10n.dart';
import 'helpers/recording_auth.dart';

/// Signed out: the screen is where the user signs in.
RecordingAuth signedOut({AuthException? error, bool googleCancels = false}) =>
    RecordingAuth(signedIn: false, error: error, googleCancels: googleCancels);

Widget app(AuthRepository repository) => ProviderScope(
  overrides: [authRepositoryProvider.overrideWithValue(repository)],
  child: const ToastificationWrapper(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AuthScreen(),
    ),
  ),
);

Future<void> fillAndSubmit(WidgetTester tester, String button) async {
  // Found by their hint: in sign-up mode a name field comes first.
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Enter your email'),
    ' me@mail.com ',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Enter your password'),
    'secret1',
  );
  await tester.tap(find.widgetWithText(ElevatedButton, button));
  // Toasts are inserted asynchronously.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('signs in by default, with a trimmed email', (tester) async {
    final repository = signedOut();
    await tester.pumpWidget(app(repository));

    await fillAndSubmit(tester, 'Sign in');

    expect(repository.calls, ['signIn me@mail.com']);
  });

  testWidgets('creates an account only in sign-up mode', (tester) async {
    final repository = signedOut();
    await tester.pumpWidget(app(repository));

    await tester.tap(find.text("Don't have an account? Create one"));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your full name'),
      '  Providence Musaghi ',
    );
    await fillAndSubmit(tester, 'Create account');

    expect(repository.calls, [
      // The confirmation email is written in the app's language.
      'signUp me@mail.com as Providence Musaghi in en',
    ]);
  });

  testWidgets('sign-up requires a name', (tester) async {
    final repository = signedOut();
    await tester.pumpWidget(app(repository));

    await tester.tap(find.text("Don't have an account? Create one"));
    await tester.pump();
    await fillAndSubmit(tester, 'Create account');

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('shows a readable error', (tester) async {
    final repository = signedOut(
      error: AuthException.fromFirebase(
        FirebaseAuthException(code: 'invalid-credential'),
      ),
    );
    await tester.pumpWidget(app(repository));

    await fillAndSubmit(tester, 'Sign in');

    expect(find.text('Incorrect email or password.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  test('maps Firebase error codes to messages', () {
    String message(String code, [AppLocalizations? l10n]) => errorMessage(
      AuthException.fromFirebase(FirebaseAuthException(code: code)),
      l10n ?? en,
    );

    expect(message('wrong-password'), 'Incorrect email or password.');
    expect(message('email-already-in-use'), contains('Sign in instead'));
    expect(message('network-request-failed'), 'No internet connection.');
    expect(message('unknown'), 'Authentication failed. Please try again.');
    expect(message('wrong-password', fr), 'E-mail ou mot de passe incorrect.');
  });

  testWidgets('forgot password: sends the link to the typed email', (
    tester,
  ) async {
    final repository = signedOut();
    await tester.pumpWidget(app(repository));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email'),
      'me@mail.com',
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    // Pre-filled with what was typed on the sign-in screen.
    expect(find.text('me@mail.com'), findsWidgets);
    await tester.tap(find.text('Send the link'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['reset me@mail.com in en']);
    expect(
      find.textContaining('If an account exists for me@mail.com'),
      findsOneWidget,
    );
  });

  testWidgets('forgot password: errors are shown in the dialog', (
    tester,
  ) async {
    final repository = signedOut(error: AuthException(AuthErrorCode.network));
    await tester.pumpWidget(app(repository));

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send the link'));
    await tester.pump();
    // Empty email: refused before calling Firebase.
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(repository.calls, isEmpty);

    await tester.enterText(find.byType(TextFormField).last, 'me@mail.com');
    await tester.tap(find.text('Send the link'));
    await tester.pumpAndSettle();
    expect(find.text('No internet connection.'), findsOneWidget);
  });

  testWidgets('no "forgot password" when creating an account', (tester) async {
    await tester.pumpWidget(app(signedOut()));
    await tester.tap(find.text("Don't have an account? Create one"));
    await tester.pump();
    expect(find.text('Forgot password?'), findsNothing);
  });

  testWidgets('continue with Google; no Apple button yet', (tester) async {
    final repository = signedOut();
    await tester.pumpWidget(app(repository));

    expect(find.text('Continue with Apple'), findsNothing);
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    expect(repository.calls, ['google']);
  });

  testWidgets('closing the Google sheet shows no error', (tester) async {
    final repository = signedOut(googleCancels: true);
    await tester.pumpWidget(app(repository));

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(Toastification), findsNothing);
  });

  testWidgets('email that already has a password: says how to sign in', (
    tester,
  ) async {
    final repository = signedOut(
      error: AuthException.fromFirebase(
        FirebaseAuthException(code: 'account-exists-with-different-credential'),
      ),
    );
    await tester.pumpWidget(app(repository));

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(
      find.textContaining('already has an account with a password'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
  });
}
