import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

String? go(
  String path, {
  String? user,
  String? session,
  bool onboarded = false,
  bool setUp = false,
}) => appRedirect(
  signedInUid: user,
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
}
