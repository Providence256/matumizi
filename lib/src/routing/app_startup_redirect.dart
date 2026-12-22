/// Where the app must go from [path], or null to stay.
String? appRedirect({
  required String? signedInUid,
  required bool emailVerified,
  required String? sessionUid,
  required bool wasOnboarded,
  required bool didAddFirstAccount,
  required String path,
}) {
  // Signed up with an email that isn't confirmed yet: nothing else until
  // the link is opened (Google and Apple accounts count as verified).
  if (signedInUid != null && !emailVerified) {
    return path == '/verify-email' ? null : '/verify-email';
  }

  // Signed in, but their data is still being opened / synced.
  if (signedInUid != null && sessionUid != signedInUid) {
    return path == '/loading' ? null : '/loading';
  }

  if (signedInUid == null) {
    // Someone already used the app here: straight to sign-in.
    if (wasOnboarded) return path == '/auth' ? null : '/auth';
    return path == '/' || path == '/auth' ? null : '/';
  }

  final isOnSetupFlow =
      path == '/default-currency' || path == '/default-account';
  if (!didAddFirstAccount) {
    return isOnSetupFlow ? null : '/default-currency';
  }

  final isOnMainApp =
      path.startsWith('/home') ||
      path.startsWith('/overview') ||
      path.startsWith('/wallet') ||
      path.startsWith('/profile') ||
      path.startsWith('/transaction');
  return isOnMainApp ? null : '/home';
}
