import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';

/// Theme chosen by the user (applied by F12).
enum AppThemePreference { system, light, dark }

/// Public profile of a user, stored in `users/{uid}`.
///
/// Pure Dart: the Firestore document never leaves the data layer.
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String uid,
    required String displayName,
    @Default('') String bio,
    String? avatarUrl,
    // 'fr' | 'en' | null (= follow the system language).
    String? locale,
    @Default(AppThemePreference.system) AppThemePreference themeMode,
    // Written by a Cloud Function (F33), never by the client.
    @Default(0) int spotsCount,
  }) = _UserProfile;
}
