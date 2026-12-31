import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/settings/presentation/settings_providers.dart';

/// Theme of the app, watched by `MaterialApp`.
class ThemeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() =>
      _toThemeMode(ref.watch(settingsRepositoryProvider).readTheme());

  /// Applied at once, saved right after.
  Future<void> set(AppThemePreference value) {
    state = _toThemeMode(value);
    return ref.read(changeThemeProvider)(value);
  }

  static ThemeMode _toThemeMode(AppThemePreference value) => switch (value) {
    AppThemePreference.system => ThemeMode.system,
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
  };
}

/// Not `autoDispose`: the theme lives as long as the app.
final themeControllerProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);
