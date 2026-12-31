// Pure Dart: usable from the domain layer.
import 'dart:async';

import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/settings/domain/repositories/settings_repository.dart';

/// Saves the language on the device, then copies it to the user's profile.
class ChangeLocale {
  const ChangeLocale(
    this._settings,
    this._profiles, {
    required this.currentUid,
  });

  final SettingsRepository _settings;
  final ProfileRepository _profiles;

  /// Uid of the signed-in user, or `null` when signed out.
  final String? Function() currentUid;

  /// [value] is `null` to follow the device language.
  Future<void> call(String? value) async {
    await _settings.saveLocale(value);
    final uid = currentUid();
    if (uid == null) return;
    // Not awaited, for the same reason as in `ChangeTheme`.
    unawaited(
      _profiles.updateProfile(uid, locale: value, clearLocale: value == null),
    );
  }
}
