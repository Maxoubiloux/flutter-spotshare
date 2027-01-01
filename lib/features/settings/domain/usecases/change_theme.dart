// Pure Dart: usable from the domain layer.
import 'dart:async';

import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/settings/domain/repositories/settings_repository.dart';

/// Saves the theme on the device, then copies it to the user's profile.
class ChangeTheme {
  const ChangeTheme(this._settings, this._profiles, {required this.currentUid});

  final SettingsRepository _settings;
  final ProfileRepository _profiles;

  /// Uid of the signed-in user, or `null` when signed out.
  final String? Function() currentUid;

  Future<void> call(AppThemePreference value) async {
    await _settings.saveTheme(value);
    final uid = currentUid();
    if (uid == null) return;
    // Not awaited: offline, a Firestore write only completes once back
    // online. A failure is ignored, the value on the device is the truth.
    unawaited(_profiles.updateProfile(uid, themeMode: value));
  }
}
