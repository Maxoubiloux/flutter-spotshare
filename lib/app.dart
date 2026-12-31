import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/deeplink/deep_link_listener.dart';
import 'package:spotshare/core/l10n/app_localizations_delegates.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/profile/presentation/controllers/profile_bootstrapper.dart';
import 'package:spotshare/features/settings/presentation/controllers/locale_controller.dart';
import 'package:spotshare/features/settings/presentation/controllers/theme_controller.dart';
import 'package:spotshare/features/sync/presentation/sync_providers.dart';
import 'package:spotshare/l10n/app_localizations.dart';

/// Root widget of the application: themes, localizations and the
/// go_router configuration from [appRouterProvider].
class SpotShareApp extends ConsumerWidget {
  const SpotShareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the profile bootstrapper alive for the whole app: it creates
    // `users/{uid}` at first sign-in. Its value (void) never changes, so
    // this watch never rebuilds the app.
    ref.watch(profileBootstrapperProvider);
    // Opens the spots of incoming links; never rebuilds the app either.
    ref.watch(deepLinkListenerProvider);
    // Sends the actions made offline; never rebuilds the app either.
    ref.watch(syncStarterProvider);
    return MaterialApp.router(
      routerConfig: ref.watch(appRouterProvider),
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeControllerProvider),
      // `null` follows the device language.
      locale: ref.watch(localeControllerProvider),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
