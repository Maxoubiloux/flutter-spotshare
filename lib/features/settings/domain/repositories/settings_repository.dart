// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';

/// Preferences kept on the device.
///
/// Reads are synchronous: the first frame already has the right theme and
/// language (no flash at startup).
abstract interface class SettingsRepository {
  AppThemePreference readTheme();
  Future<void> saveTheme(AppThemePreference value);

  /// `'fr'`, `'en'`, or `null` to follow the device language.
  String? readLocale();
  Future<void> saveLocale(String? value);
}
