import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/authentication/application/account_watcher.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/presentation/signed_out_notice.dart';

import 'helpers/l10n.dart';
import 'helpers/recording_auth.dart';

void main() {
  late List<String> calls;
  late List<AccountStatus> notices;

  /// Signed in as alice; Firebase answers [status].
  AccountWatcher watcher(AccountStatus status) => AccountWatcher(
    auth: RecordingAuth(calls: calls, status: status),
    stopSync: () async => calls.add('stopSync'),
    deleteLocalData: (uid) async => calls.add('erase $uid'),
    onSignedOut: notices.add,
  );

  setUp(() {
    calls = [];
    notices = [];
  });

  test('deleted elsewhere: stops syncing, signs out, erases the phone '
      'copy, in that order', () async {
    await watcher(AccountStatus.deleted).check();

    expect(calls, ['check', 'stopSync', 'signOut', 'erase alice']);
    expect(notices, [AccountStatus.deleted]);
  });

  test('disabled or session revoked: signs out, keeps the data', () async {
    for (final status in [AccountStatus.disabled, AccountStatus.revoked]) {
      calls.clear();
      await watcher(status).check();
      expect(calls, ['check', 'signOut'], reason: '$status');
    }
    expect(notices, [AccountStatus.disabled, AccountStatus.revoked]);
  });

  test('still there, or no answer (offline): nothing happens', () async {
    for (final status in [AccountStatus.active, AccountStatus.unknown]) {
      calls.clear();
      await watcher(status).check();
      expect(calls, ['check'], reason: '$status');
    }
    expect(notices, isEmpty);
  });

  test('signed out: does not even ask', () async {
    final auth = RecordingAuth(
      calls: calls,
      status: AccountStatus.deleted,
      signedIn: false,
    );
    await AccountWatcher(
      auth: auth,
      stopSync: () async => calls.add('stopSync'),
      deleteLocalData: (uid) async => calls.add('erase $uid'),
      onSignedOut: notices.add,
    ).check();

    expect(calls, isEmpty);
  });

  test('two checks at once: only one runs', () async {
    final w = watcher(AccountStatus.deleted);
    await Future.wait([w.check(), w.check()]);

    expect(calls.where((c) => c == 'signOut'), hasLength(1));
  });

  test('messages, in both languages', () {
    expect(
      signedOutMessage(AccountStatus.deleted, fr),
      'Ce compte a été supprimé. Vous avez été déconnecté.',
    );
    expect(
      signedOutMessage(AccountStatus.revoked, en),
      'Your session ended. Please sign in again.',
    );
    expect(
      signedOutMessage(AccountStatus.disabled, fr),
      'Ce compte a été désactivé.',
    );
  });
}
