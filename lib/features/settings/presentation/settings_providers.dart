import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:spotshare/features/settings/domain/repositories/settings_repository.dart';
import 'package:spotshare/features/settings/domain/usecases/change_locale.dart';
import 'package:spotshare/features/settings/domain/usecases/change_theme.dart';

// Dependency wiring of the settings feature.

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(ref.watch(sharedPreferencesProvider)),
);

final changeThemeProvider = Provider<ChangeTheme>(
  (ref) => ChangeTheme(
    ref.watch(settingsRepositoryProvider),
    ref.watch(profileRepositoryProvider),
    // Read when the user changes the setting: always the current session.
    currentUid: () => ref.read(currentUserIdProvider),
  ),
);

final changeLocaleProvider = Provider<ChangeLocale>(
  (ref) => ChangeLocale(
    ref.watch(settingsRepositoryProvider),
    ref.watch(profileRepositoryProvider),
    currentUid: () => ref.read(currentUserIdProvider),
  ),
);
