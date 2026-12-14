import 'package:spotshare/features/profile/data/dtos/user_profile_dto.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';

UserProfile userProfileFromDto(UserProfileDto dto) {
  return UserProfile(
    uid: dto.uid,
    displayName: dto.displayName,
    bio: dto.bio,
    avatarUrl: dto.avatarUrl,
    locale: dto.locale,
    themeMode: themePreferenceFromName(dto.themeMode),
    spotsCount: dto.spotsCount,
  );
}

/// `'light'` → [AppThemePreference.light]; an unknown value falls back to
/// [AppThemePreference.system] instead of crashing.
AppThemePreference themePreferenceFromName(String name) {
  return AppThemePreference.values.asNameMap()[name] ??
      AppThemePreference.system;
}
