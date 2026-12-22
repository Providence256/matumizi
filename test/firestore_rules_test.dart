import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/sync/application/settings_sync.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';

/// firestore.rules lists the collections users may write: a collection
/// added to the app but not to the rules would be refused by Firestore.
/// The rules themselves are tested in firestore-tests/ (npm test).
void main() {
  final rules = File('firestore.rules').readAsStringSync();

  test('the rules allow every collection the app syncs, and no other', () {
    final body = RegExp(
      r'function isModelCollection\(collection\) \{.*?\[(.*?)\]',
      dotAll: true,
    ).firstMatch(rules)![1]!;
    final names = RegExp(r"'([^']+)'").allMatches(body).map((m) => m[1]);

    expect([...names, SettingsSync.collection], UserSync.allCollections);
  });

  test('the rules know the settings document', () {
    expect(rules, contains("collection == '${SettingsSync.collection}'"));
    expect(rules, contains("docId == '${SettingsSync.docId}'"));
  });
}
