import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/app_localizations_delegates.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/l10n/app_localizations.dart';

/// Root widget of the application.
///
/// F03 switches to
/// `MaterialApp.router` with go_router.
class SpotShareApp extends ConsumerWidget {
  const SpotShareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Follows the system for now; F12 makes it user-selectable.
      themeMode: ThemeMode.system,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(),
    );
  }
}
