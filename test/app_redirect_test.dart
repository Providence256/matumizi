import 'package:matumizi/src/routing/app_startup_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

String? go(
  String path, {
  String? user,
  bool verified = true,
  String? session,
  bool onboarded = false,
  bool setUp = false,
}) => appRedirect(
  signedInUid: user,
  emailVerified: verified,
  sessionUid: session,
  wasOnboarded: onboarded,
  didAddFirstAccount: setUp,
  path: path,
);

void main() {
  test('first launch: onboarding, then sign-in', () {
    expect(go('/home'), '/');
    expect(go('/'), isNull);
    expect(go('/auth'), isNull);
  });

  test('signed out on a used device: sign-in', () {
    expect(go('/', onboarded: true), '/auth');
    expect(go('/home', onboarded: true), '/auth');
  });

  test("signed in, data not open yet: loading (not someone else's data)", () {
    expect(go('/home', user: 'bob', session: null), '/loading');
    // The previous user's session must not show for the new one.
    expect(go('/home', user: 'bob', session: 'alice'), '/loading');
    expect(go('/loading', user: 'bob'), isNull);
  });

  test('signed in, nothing set up: setup flow', () {
    expect(go('/loading', user: 'a', session: 'a'), '/default-currency');
    expect(go('/default-account', user: 'a', session: 'a'), isNull);
  });

  test('signed in and set up: the app', () {
    expect(go('/loading', user: 'a', session: 'a', setUp: true), '/home');
    expect(go('/auth', user: 'a', session: 'a', setUp: true), '/home');
    expect(go('/wallet/budget', user: 'a', session: 'a', setUp: true), isNull);
  });

  test('signed up, email not verified: verification screen only', () {
    expect(go('/home', user: 'a', verified: false), '/verify-email');
    expect(go('/auth', user: 'a', verified: false), '/verify-email');
    // Even before the data is open, and with the app already set up.
    expect(
      go('/loading', user: 'a', verified: false, session: 'a', setUp: true),
      '/verify-email',
    );
    expect(go('/verify-email', user: 'a', verified: false), isNull);
  });

  test('email verified: leaves the verification screen', () {
    expect(go('/verify-email', user: 'a', session: 'a', setUp: true), '/home');
    expect(go('/verify-email', user: 'a', session: null), '/loading');
  });

  test('signed out on the verification screen: back to sign-in', () {
    expect(go('/verify-email', onboarded: true), '/auth');
  });
}
