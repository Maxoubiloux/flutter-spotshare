import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/settings/presentation/controllers/theme_controller.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockProfileRepository profiles;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    profiles = MockProfileRepository();
  });

  ProviderContainer container({String? uid}) => ProviderContainer.test(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      profileRepositoryProvider.overrideWithValue(profiles),
      currentUserIdProvider.overrideWithValue(uid),
    ],
  );

  test('set updates state and saves preference', () async {
    when(() => profiles.updateProfile('u1', themeMode: AppThemePreference.dark))
        .thenAnswer((_) async => const Success(null));
    final c = container(uid: 'u1');
    expect(c.read(themeControllerProvider), ThemeMode.system);

    await c.read(themeControllerProvider.notifier).set(AppThemePreference.dark);

    expect(c.read(themeControllerProvider), ThemeMode.dark);
    expect(prefs.getString('settings.theme'), 'dark');
    verify(
      () => profiles.updateProfile('u1', themeMode: AppThemePreference.dark),
    ).called(1);
  });

  test(
    'set completes even if the profile write never does (offline)',
    () async {
      when(
        () => profiles.updateProfile('u1', themeMode: AppThemePreference.dark),
      ).thenAnswer((_) => Completer<Result<void>>().future);

      await container(uid: 'u1')
          .read(themeControllerProvider.notifier)
          .set(AppThemePreference.dark)
          .timeout(const Duration(seconds: 1));

      expect(prefs.getString('settings.theme'), 'dark');
    },
  );

  test('signed out, the theme is only saved on the device', () async {
    await container()
        .read(themeControllerProvider.notifier)
        .set(AppThemePreference.light);

    expect(prefs.getString('settings.theme'), 'light');
    verifyZeroInteractions(profiles);
  });
}
