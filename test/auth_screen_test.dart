import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/authentication/presentation/auth_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'helpers/l10n.dart';

/// Records calls instead of talking to Firebase.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.error, this.googleCancels = false});

  final AuthException? error;

  /// The user closes the Google sheet.
  final bool googleCancels;
  final calls = <String>[];

  @override
  bool get isExistingUser => false;

  @override
  Future<void> signIn(String email, String password) async {
    calls.add('signIn $email');
    if (error != null) throw error!;
  }

  @override
  Future<void> signUp(
    String email,
    String password, {
    String? name,
    String? languageCode,
  }) async {
    calls.add('signUp $email as $name in $languageCode');
    if (error != null) throw error!;
  }

  @override
  Future<void> updateDisplayName(String name) async =>
      calls.add('rename $name');

  @override
  Stream<AppUser?> userChanges() => const Stream.empty();

  @override
  Future<void> sendPasswordResetEmail(
    String email, {
    String? languageCode,
  }) async {
    calls.add('reset ${email.trim()} in $languageCode');
    if (error != null) throw error!;
  }

  @override
  Future<void> sendEmailVerification({String? languageCode}) async =>
      calls.add('verify in $languageCode');

  @override
  Future<bool> reloadUser() async => false;

  @override
  Future<AccountStatus> checkAccount() async => AccountStatus.active;

  @override
  Future<bool> signInWithGoogle() async {
    calls.add('google');
    if (error != null) throw error!;
    return !googleCancels;
  }

  @override
  Future<bool> reauthenticateWithGoogle() async => true;

  @override
  bool get hasPassword => true;

  @override
  Future<void> reauthenticate(String password) async {}

  @override
  Future<void> deleteCurrentUser() async {}

  @override
  Future<void> signOut() async {}

  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> authStateChanges() => const Stream.empty();
}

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
    final repository = FakeAuthRepository();
    await tester.pumpWidget(app(repository));

    await fillAndSubmit(tester, 'Sign in');

    expect(repository.calls, ['signIn me@mail.com']);
  });

  testWidgets('creates an account only in sign-up mode', (tester) async {
    final repository = FakeAuthRepository();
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
    final repository = FakeAuthRepository();
    await tester.pumpWidget(app(repository));

    await tester.tap(find.text("Don't have an account? Create one"));
    await tester.pump();
    await fillAndSubmit(tester, 'Create account');

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('shows a readable error', (tester) async {
    final repository = FakeAuthRepository(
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
    final repository = FakeAuthRepository();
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
    final repository = FakeAuthRepository(
      error: AuthException(AuthErrorCode.network),
    );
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
    await tester.pumpWidget(app(FakeAuthRepository()));
    await tester.tap(find.text("Don't have an account? Create one"));
    await tester.pump();
    expect(find.text('Forgot password?'), findsNothing);
  });

  testWidgets('continue with Google; no Apple button yet', (tester) async {
    final repository = FakeAuthRepository();
    await tester.pumpWidget(app(repository));

    expect(find.text('Continue with Apple'), findsNothing);
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    expect(repository.calls, ['google']);
  });

  testWidgets('closing the Google sheet shows no error', (tester) async {
    final repository = FakeAuthRepository(googleCancels: true);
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
    final repository = FakeAuthRepository(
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
