import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:spotshare/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:spotshare/features/profile/data/dtos/user_profile_dto.dart';
import 'package:spotshare/features/profile/data/mappers/user_profile_mapper.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/profile/domain/value_objects/initial_display_name.dart';

/// [ProfileRepository] backed by Firestore (`users`) and Storage
/// (`avatars`). Converts every Firebase exception into a [Failure].
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote, this._avatars);

  final ProfileRemoteDataSource _remote;
  final AvatarStorageDataSource _avatars;

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    try {
      await for (final dto in _remote.watchProfile(uid)) {
        yield dto == null ? null : userProfileFromDto(dto);
      }
    } on FirebaseException catch (error) {
      throw _mapFailure(error);
    } catch (error) {
      throw UnknownFailure('unknown', error);
    }
  }

  @override
  Future<Result<void>> ensureProfile(AppUser user) => _guard(
    () => _remote.ensureProfile(
      UserProfileDto(
        uid: user.uid,
        displayName: InitialDisplayName.of(user),
        // A Google account comes with a photo: use it as the first avatar.
        avatarUrl: user.photoUrl,
      ),
      fallbackName: InitialDisplayName.fallback(user),
    ),
  );

  @override
  Future<Result<void>> updateProfile(
    String uid, {
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? locale,
    bool clearLocale = false,
    AppThemePreference? themeMode,
  }) {
    // Only the given fields are sent: the rules check the changed keys.
    // `'key': ?value` (null-aware element) adds the entry only when
    // `value` is not null.
    final fields = <String, Object?>{
      'displayName': ?displayName,
      'bio': ?bio,
      'avatarUrl': ?avatarUrl,
      'locale': ?locale,
      if (clearLocale) 'locale': null,
      'themeMode': ?themeMode?.name,
    };
    if (fields.isEmpty) return Future.value(const Success<void>(null));
    return _guard(() => _remote.updateProfile(uid, fields));
  }

  @override
  Future<Result<String>> uploadAvatar(String uid, String localPath) =>
      _guard(() => _avatars.upload(uid, localPath));

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on FirebaseException catch (error) {
      return Err(_mapFailure(error));
    } on TimeoutException {
      return const Err(NetworkFailure());
    } catch (error) {
      return Err(UnknownFailure('unknown', error));
    }
  }

  /// Firestore and Storage codes (Storage's `storage/` prefix is removed
  /// by FlutterFire).
  Failure _mapFailure(FirebaseException error) => switch (error.code) {
    'permission-denied' ||
    'unauthorized' ||
    'unauthenticated' => const PermissionFailure(),
    'not-found' || 'object-not-found' => const NotFoundFailure(),
    'unavailable' || 'retry-limit-exceeded' => const NetworkFailure(),
    _ => UnknownFailure(error.code, error),
  };
}
