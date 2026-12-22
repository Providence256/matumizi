import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/authentication/presentation/verify_email_screen.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:toastification/toastification.dart';

/// A signed-in email account; [verified] flips when the "link is opened".
class FakeAuth implements AuthRepository {
  bool verified = false;
  final calls = <String>[];

  @override
  AppUser? get currentUser =>
      AppUser(uid: 'u', email: 'jane@mail.com', emailVerified: verified);

  @override
  Future<void> sendEmailVerification({String? languageCode}) async =>
      calls.add('send in $languageCode');

  @override
  Future<bool> reloadUser() async {
    calls.add('reload');
    return verified;
  }

  @override
  Future<void> signOut() async => calls.add('signOut');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The screen behind a router that lets verified users through, like the
/// app's (see appRedirect).
Widget app(FakeAuth auth, {Locale locale = const Locale('en')}) {
  final router = GoRouter(
    initialLocation: '/verify-email',
    redirect: (context, state) =>
        auth.currentUser!.emailVerified ? '/home' : null,
    routes: [
      GoRoute(
        path: '/verify-email',
        builder: (_, _) => const VerifyEmailScreen(),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Text('HOME')),
    ],
  );
  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(auth)],
    child: ToastificationWrapper(
      child: MaterialApp.router(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
}

/// Toasts are inserted asynchronously, over a few frames.
Future<void> showToasts(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Lets the toasts close, so no timer is left when the test ends.
Future<void> settleToasts(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 6));

void main() {
  testWidgets('tells where the link was sent', (tester) async {
    await tester.pumpWidget(app(FakeAuth()));
    await tester.pump();

    expect(find.text('Verify your email'), findsOneWidget);
    expect(find.textContaining('jane@mail.com'), findsOneWidget);
  });

  testWidgets('resend waits 60 s (the email was just sent)', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.pump();

    expect(find.text('Resend in 60 s'), findsOneWidget);
    await tester.tap(find.text('Resend in 60 s'));
    await tester.pump(const Duration(seconds: 59));
    expect(find.text('Resend in 1 s'), findsOneWidget);
    // Only the automatic checks so far, no email.
    expect(auth.calls.toSet(), {'reload'});

    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Resend the email'));
    await tester.pump();

    await showToasts(tester);

    expect(auth.calls.where((c) => c != 'reload'), ['send in en']);
    expect(find.text('Email sent to jane@mail.com.'), findsOneWidget);
    // And the wait starts again.
    expect(find.text('Resend in 59 s'), findsOneWidget);
    await settleToasts(tester);
  });

  testWidgets('"I\'ve verified it" before opening the link', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.pump();

    await tester.tap(find.text("I've verified it"));
    await tester.pump();

    await showToasts(tester);

    expect(auth.calls, ['reload']);
    expect(find.textContaining("isn't verified yet"), findsOneWidget);
    expect(find.text('HOME'), findsNothing);
    await settleToasts(tester);
  });

  testWidgets('once the link is opened, lets the user in', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.pump();

    auth.verified = true;
    await tester.tap(find.text("I've verified it"));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('checks by itself when the user comes back', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.pump();

    auth.verified = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(auth.calls, ['reload']);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('"Use another address" signs out', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.pump();

    await tester.tap(find.text('Use another address'));
    await tester.pump();

    expect(auth.calls, ['signOut']);
  });

  testWidgets('in French', (tester) async {
    await tester.pumpWidget(app(FakeAuth(), locale: const Locale('fr')));
    await tester.pump();

    expect(find.text('Vérifiez votre e-mail'), findsOneWidget);
    expect(find.text("J'ai vérifié"), findsOneWidget);
    expect(find.text('Renvoyer dans 60 s'), findsOneWidget);
  });

  testWidgets('moves on by itself once the link is opened elsewhere', (
    tester,
  ) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.pump();

    // Not yet: the screen keeps asking, quietly.
    await tester.pump(VerifyEmailScreen.pollInterval);
    expect(auth.calls, ['reload']);
    expect(find.text('HOME'), findsNothing);

    // The link is clicked, e.g. on a computer.
    auth.verified = true;
    await tester.pump(VerifyEmailScreen.pollInterval);
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
  });
}
