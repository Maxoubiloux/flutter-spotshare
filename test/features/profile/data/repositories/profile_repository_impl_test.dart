import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:spotshare/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:spotshare/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';

import '../../../../helpers/fixtures.dart';

class MockAvatarStorageDataSource extends Mock
    implements AvatarStorageDataSource {}

void main() {
  late FakeFirebaseFirestore firestore;
  late MockAvatarStorageDataSource avatars;
  late ProfileRepositoryImpl repository;

  DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      firestore.collection('users').doc(uid);

  setUp(() {
    firestore = FakeFirebaseFirestore();
    avatars = MockAvatarStorageDataSource();
    repository = ProfileRepositoryImpl(
      ProfileRemoteDataSource(firestore),
      avatars,
    );
  });

  test('ensureProfile creates the document only once', () async {
    expect(await repository.ensureProfile(fakeUser), isA<Success<void>>());
    final created = (await userDoc(fakeUser.uid).get()).data()!;
    expect(created['displayName'], 'Alice');
    expect(created['themeMode'], 'system');
    expect(created['createdAt'], isA<Timestamp>());
    // The client never writes the counter (rules + Cloud Function).
    expect(created.containsKey('spotsCount'), isFalse);

    await userDoc(fakeUser.uid).update({'bio': 'Coffee lover'});
    await repository.ensureProfile(fakeUser);

    expect((await userDoc(fakeUser.uid).get()).data()!['bio'], 'Coffee lover');
  });

  test('ensureProfile replaces the fallback name once the real name is '
      'known', () async {
    // Email sign-up: the session starts before the name is saved.
    const withoutName = AppUser(uid: 'u2', email: 'bob@spotshare.app');
    await repository.ensureProfile(withoutName);
    expect((await userDoc('u2').get()).data()!['displayName'], 'bob');

    await repository.ensureProfile(withoutName.copyWith(displayName: 'Bobby'));
    expect((await userDoc('u2').get()).data()!['displayName'], 'Bobby');

    // A name chosen by the user is never replaced.
    await userDoc('u2').update({'displayName': 'Robert'});
    await repository.ensureProfile(withoutName.copyWith(displayName: 'Bobby'));
    expect((await userDoc('u2').get()).data()!['displayName'], 'Robert');
  });

  test('watchProfile maps the document to UserProfile', () async {
    await userDoc('u1').set({
      'displayName': 'Alice',
      'bio': 'Street art',
      'avatarUrl': 'https://example.com/a.jpg',
      'locale': 'en',
      'themeMode': 'dark',
      'spotsCount': 3,
    });

    expect(
      await repository.watchProfile('u1').first,
      const UserProfile(
        uid: 'u1',
        displayName: 'Alice',
        bio: 'Street art',
        avatarUrl: 'https://example.com/a.jpg',
        locale: 'en',
        themeMode: AppThemePreference.dark,
        spotsCount: 3,
      ),
    );
  });

  test('watchProfile emits null when the document is missing', () async {
    expect(await repository.watchProfile('nobody').first, isNull);
  });

  test('updateProfile only writes the given fields', () async {
    await userDoc('u1').set({'displayName': 'Alice', 'bio': 'Old'});

    await repository.updateProfile(
      'u1',
      bio: 'New',
      themeMode: AppThemePreference.light,
    );

    expect((await userDoc('u1').get()).data(), {
      'displayName': 'Alice',
      'bio': 'New',
      'themeMode': 'light',
    });
  });

  test('updateProfile can reset the language to the device one', () async {
    await userDoc('u1').set({'displayName': 'Alice', 'locale': 'en'});

    await repository.updateProfile('u1', clearLocale: true);

    expect((await userDoc('u1').get()).data()!['locale'], isNull);
  });

  test('uploadAvatar maps a Storage refusal to PermissionFailure', () async {
    when(() => avatars.upload('u1', '/tmp/a.jpg')).thenThrow(
      FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
    );

    final result = await repository.uploadAvatar('u1', '/tmp/a.jpg');

    expect(
      result.fold((_) => null, (failure) => failure),
      isA<PermissionFailure>(),
    );
  });
}
