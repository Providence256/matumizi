import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';

/// The web page that deletes an account (hosting/delete-account/) erases
/// the user's Firestore collections itself: a collection added to the app
/// but not to the page would be left behind.
void main() {
  test('the deletion web page erases every collection the app syncs', () {
    final source = File(
      'hosting/delete-account/collections.js',
    ).readAsStringSync();
    final list = RegExp(r'\[(.*?)\]', dotAll: true).firstMatch(source)![1]!;
    final names = RegExp(
      r"'([^']+)'",
    ).allMatches(list).map((m) => m[1]).toList();

    expect(names, UserSync.allCollections);
  });
}
