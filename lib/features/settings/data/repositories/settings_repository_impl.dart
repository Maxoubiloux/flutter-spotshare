import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/settings/domain/repositories/settings_repository.dart';

/// [SettingsRepository] on `SharedPreferences`, already loaded in `main()`.
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._prefs);

  static const themeKey = 'settings.theme';
  static const localeKey = 'settings.locale';

  final SharedPreferences _prefs;

  /// A missing or unknown value means "follow the system".
  @override
  AppThemePreference readTheme() =>
      AppThemePreference.values.asNameMap()[_prefs.getString(themeKey)] ??
      AppThemePreference.system;

  @override
  Future<void> saveTheme(AppThemePreference value) =>
      _prefs.setString(themeKey, value.name);

  @override
  String? readLocale() => _prefs.getString(localeKey);

  @override
  Future<void> saveLocale(String? value) => value == null
      ? _prefs.remove(localeKey)
      : _prefs.setString(localeKey, value);
}
