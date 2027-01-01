// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';

/// Access to the `users/{uid}` profiles and to the avatar files.
abstract interface class ProfileRepository {
  /// Live profile; `null` while the document does not exist. A read error
  /// is a stream error carrying a `Failure`.
  Stream<UserProfile?> watchProfile(String uid);

  /// Creates `users/{uid}` if it does not exist yet (first sign-in).
  /// Calling it again does not overwrite the profile.
  Future<Result<void>> ensureProfile(AppUser user);

  /// Updates the given fields; a `null` argument leaves the field unchanged.
  /// [clearLocale] resets the language to "follow the device".
  Future<Result<void>> updateProfile(
    String uid, {
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? locale,
    bool clearLocale = false,
    AppThemePreference? themeMode,
  });

  /// Uploads the photo at [localPath] as the avatar and returns its URL.
  Future<Result<String>> uploadAvatar(String uid, String localPath);
}
