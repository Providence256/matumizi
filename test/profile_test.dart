import 'dart:io';
import 'dart:typed_data';

import 'package:matumizi/src/features/profile/data/profile_photo_repository.dart';
import 'package:matumizi/src/features/transaction/data/attachment_repository.dart';
import 'package:matumizi/src/features/authentication/data/auth_repository.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/profile/presentation/profile_photo_controller.dart';
import 'package:matumizi/src/features/profile/presentation/profile_screen.dart';
import 'package:matumizi/src/features/profile/presentation/widgets/user_avatar.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;
import 'package:toastification/toastification.dart';

const providence = AppUser(
  uid: 'u1',
  email: 'providence@mail.com',
  displayName: 'Providence Musaghi',
);

class FakeAuthRepository implements AuthRepository {
  final renamed = <String>[];

  @override
  Future<void> updateDisplayName(String name) async => renamed.add(name);

  @override
  AppUser? get currentUser => providence;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('AppUser', () {
    test('name: display name, else the start of the email', () {
      expect(providence.name, 'Providence Musaghi');
      expect(
        const AppUser(uid: 'u', email: 'jane.doe@mail.com').name,
        'jane.doe',
      );
      expect(
        const AppUser(uid: 'u', email: 'a@b.c', displayName: '  ').name,
        'a',
      );
    });

    test('initials', () {
      expect(providence.initials, 'PM');
      expect(
        const AppUser(
          uid: 'u',
          email: 'x',
          displayName: 'Jean Paul Kabila',
        ).initials,
        'JK',
      );
      expect(
        const AppUser(uid: 'u', email: 'jane.doe@mail.com').initials,
        'JD',
      );
      expect(const AppUser(uid: 'u', email: 'zoe@mail.com').initials, 'Z');
      expect(
        const AppUser(uid: 'u', email: 'x', displayName: 'élodie').initials,
        'É',
      );
      expect(const AppUser(uid: 'u', email: null).initials, '');
    });
  });

  group('ProfilePhotoController', () {
    late Directory dir;
    late Box<String> preferences;
    late AttachmentRepository storage;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('profile_photo');
      preferences = await Hive.openBox<String>(
        'prefs${DateTime.now().microsecondsSinceEpoch}',
        bytes: Uint8List(0),
      );
      storage = AttachmentRepository(Directory(p.join(dir.path, 'docs')));
    });

    tearDown(() async {
      await preferences.close();
      await dir.delete(recursive: true);
    });

    File picked(String name) =>
        File(p.join(dir.path, name))..writeAsStringSync(name);

    /// A new container each time, so the photo is read again from storage.
    ProfilePhotoController controller(String uid) {
      final container = ProviderContainer(
        overrides: [
          profilePhotoRepositoryProvider.overrideWithValue(
            ProfilePhotoRepository(preferences),
          ),
          attachmentRepositoryProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);
      // Auto-disposed otherwise: nothing else listens to it here.
      container.listen(profilePhotoProvider(uid), (_, _) {});
      return container.read(profilePhotoProvider(uid).notifier);
    }

    test('upload, replace and remove', () async {
      final photo = controller('u1');
      expect(photo.hasPhoto, isFalse);

      await photo.setPhoto(picked('first.jpg').path);
      final first = photo.absolutePath!;
      expect(File(first).readAsStringSync(), 'first.jpg');

      await photo.setPhoto(picked('second.jpg').path);
      final second = photo.absolutePath!;
      expect(second, isNot(first));
      expect(File(second).readAsStringSync(), 'second.jpg');
      // The replaced photo is deleted.
      expect(File(first).existsSync(), isFalse);

      // Survives a restart.
      expect(controller('u1').absolutePath, second);

      await photo.removePhoto();
      expect(photo.hasPhoto, isFalse);
      expect(File(second).existsSync(), isFalse);
      expect(controller('u1').hasPhoto, isFalse);
    });

    test('each account has its own photo', () async {
      await controller('u1').setPhoto(picked('a.jpg').path);
      expect(controller('u2').hasPhoto, isFalse);
    });
  });

  group('UserAvatar', () {
    Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

    testWidgets('initials when there is no photo', (tester) async {
      await tester.pumpWidget(wrap(const UserAvatar(user: providence)));
      expect(find.text('PM'), findsOneWidget);
    });

    testWidgets('the photo uploaded on the device comes first', (tester) async {
      await tester.pumpWidget(
        wrap(
          const UserAvatar(
            user: AppUser(
              uid: 'u',
              email: 'x',
              photoUrl: 'https://example.com/me.jpg',
            ),
            localPhotoPath: '/photos/me.jpg',
          ),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<FileImage>());
    });

    testWidgets('then the Firebase profile photo', (tester) async {
      await tester.pumpWidget(
        wrap(
          const UserAvatar(
            user: AppUser(
              uid: 'u',
              email: 'x',
              photoUrl: 'https://example.com/me.jpg',
            ),
          ),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<NetworkImage>());
    });
  });

  group('ProfileScreen', () {
    late Box<String> preferences;
    late FakeAuthRepository auth;

    setUp(() async {
      preferences = await Hive.openBox<String>(
        'screen${DateTime.now().microsecondsSinceEpoch}',
        bytes: Uint8List(0),
      );
      auth = FakeAuthRepository();
    });

    tearDown(() => preferences.close());

    Widget app() => ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        currentUserProvider.overrideWith((ref) => Stream.value(providence)),
        profilePhotoRepositoryProvider.overrideWithValue(
          ProfilePhotoRepository(preferences),
        ),
        attachmentRepositoryProvider.overrideWithValue(
          AttachmentRepository(Directory.systemTemp),
        ),
      ],
      child: const ToastificationWrapper(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProfileScreen(),
        ),
      ),
    );

    testWidgets('shows the signed-in user', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('Providence Musaghi'), findsOneWidget);
      expect(find.text('providence@mail.com'), findsOneWidget);
      expect(find.text('PM'), findsOneWidget);
    });

    testWidgets('tapping the photo offers to change it', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(UserAvatar));
      await tester.pumpAndSettle();

      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Choose from gallery'), findsOneWidget);
      // Nothing to remove yet.
      expect(find.text('Remove photo'), findsNothing);
    });

    testWidgets('the name can be edited', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Providence Musaghi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '  Providence M. ');
      await tester.tap(find.text('Save'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(auth.renamed, ['Providence M.']);
      expect(find.text('Name updated'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
