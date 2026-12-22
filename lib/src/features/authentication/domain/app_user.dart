// Flutter re-exports package:characters (user-perceived letters: emoji, accents).
import 'package:flutter/widgets.dart' show StringCharacters;

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = true,
  });

  final String uid;
  final String? email;

  /// Set at sign-up (or by a social provider); may be null on old accounts.
  final String? displayName;

  /// Photo from the Firebase profile (e.g. Google). The photo uploaded in
  /// the app is stored on the device instead (see ProfilePhotoController).
  final String? photoUrl;

  /// Whether the user proved the email is theirs (link sent at sign-up).
  /// Always true for Google and Apple accounts: the provider checked it.
  final bool emailVerified;

  /// What to call the user: their name, else the start of their email.
  String get name {
    final display = displayName?.trim();
    if (display != null && display.isNotEmpty) return display;
    final address = email ?? '';
    return address.contains('@') ? address.split('@').first : address;
  }

  /// "Providence Musaghi" -> "PM", "jane" -> "J". Empty if nothing to use.
  String get initials {
    final words = name
        .split(RegExp(r'[\s._-]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    final letters = words.length == 1
        ? words.first.characters.first
        : words.first.characters.first + words.last.characters.first;
    return letters.toUpperCase();
  }

  @override
  String toString() =>
      'AppUser(uid: $uid, email: $email, name: $displayName, '
      'verified: $emailVerified)';

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.uid == uid &&
      other.email == email &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl &&
      other.emailVerified == emailVerified;

  @override
  int get hashCode =>
      Object.hash(uid, email, displayName, photoUrl, emailVerified);
}
