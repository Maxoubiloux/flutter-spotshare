import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/settings/presentation/controllers/locale_controller.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockProfileRepository profiles;
  late SharedPreferences prefs;

  Future<ProviderContainer> container(Map<String, Object> stored) async {
    SharedPreferences.setMockInitialValues(stored);
    prefs = await SharedPreferences.getInstance();
    profiles = MockProfileRepository();
    when(
      () => profiles.updateProfile(
        any(),
        locale: any(named: 'locale'),
        clearLocale: any(named: 'clearLocale'),
      ),
    ).thenAnswer((_) async => const Success(null));
    return ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        profileRepositoryProvider.overrideWithValue(profiles),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
  }

  test('null locale means device language', () async {
    final c = await container({'settings.locale': 'en'});
    expect(c.read(localeControllerProvider), const Locale('en'));

    await c.read(localeControllerProvider.notifier).set(null);

    expect(c.read(localeControllerProvider), isNull);
    expect(prefs.getString('settings.locale'), isNull);
    verify(() => profiles.updateProfile('u1', clearLocale: true)).called(1);
  });

  test('set saves the language on the device and in the profile', () async {
    final c = await container({});
    await c.read(localeControllerProvider.notifier).set('fr');

    expect(c.read(localeControllerProvider), const Locale('fr'));
    expect(prefs.getString('settings.locale'), 'fr');
    verify(() => profiles.updateProfile('u1', locale: 'fr')).called(1);
  });
}
