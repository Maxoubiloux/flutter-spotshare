// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/profile/domain/value_objects/bio.dart';

/// Validates then saves profile changes. A `null` field is left unchanged.
class UpdateProfile {
  const UpdateProfile(this._repository);
  final ProfileRepository _repository;

  Future<Result<void>> call(
    String uid, {
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? locale,
    AppThemePreference? themeMode,
  }) async {
    // Checked again here even if the form already did: the domain never
    // trusts the UI.
    final failure =
        (displayName == null ? null : DisplayName.validate(displayName)) ??
        (bio == null ? null : Bio.validate(bio));
    if (failure != null) return Err(failure);

    return _repository.updateProfile(
      uid,
      displayName: displayName?.trim(),
      bio: bio?.trim(),
      avatarUrl: avatarUrl,
      locale: locale,
      themeMode: themeMode,
    );
  }
}
