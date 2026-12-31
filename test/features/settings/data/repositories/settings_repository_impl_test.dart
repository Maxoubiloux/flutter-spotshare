import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/settings/data/repositories/settings_repository_impl.dart';

void main() {
  Future<SettingsRepositoryImpl> repository([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    return SettingsRepositoryImpl(await SharedPreferences.getInstance());
  }

  test('returns system theme by default', () async {
    expect((await repository()).readTheme(), AppThemePreference.system);
  });

  test('an unknown stored theme falls back to system', () async {
    final settings = await repository({'settings.theme': 'sepia'});
    expect(settings.readTheme(), AppThemePreference.system);
  });

  test('persists and reads theme', () async {
    final settings = await repository();
    await settings.saveTheme(AppThemePreference.dark);
    expect(settings.readTheme(), AppThemePreference.dark);
  });

  test('persists and reads locale', () async {
    final settings = await repository();
    expect(settings.readLocale(), isNull);
    await settings.saveLocale('en');
    expect(settings.readLocale(), 'en');
    await settings.saveLocale(null);
    expect(settings.readLocale(), isNull);
  });
}
