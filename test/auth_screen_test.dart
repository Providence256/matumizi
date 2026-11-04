import 'package:expense_tracker/features/authentication/data/auth_repository.dart';
import 'package:expense_tracker/features/authentication/domain/app_user.dart';
import 'package:expense_tracker/features/authentication/presentation/auth_screen.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'helpers/l10n.dart';

/// Records calls instead of talking to Firebase.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.error});

  final AuthException? error;
  final calls = <String>[];

  @override
  bool get isExistingUser => false;

  @override
  Future<void> signIn(String email, String password) async {
    calls.add('signIn $email');
    if (error != null) throw error!;
  }

  @override
  Future<void> signUp(String email, String password, {String? name}) async {
    calls.add('signUp $email as $name');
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
  child: ToastificationWrapper(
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

    await fillAndSubmit(tester, 'Sign In');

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

    expect(repository.calls, ['signUp me@mail.com as Providence Musaghi']);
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

    await fillAndSubmit(tester, 'Sign In');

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
}
