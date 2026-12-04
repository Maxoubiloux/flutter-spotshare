import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 exposes `Override` from misc.dart.
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/app_localizations_delegates.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/l10n/app_localizations.dart';

/// Pumps [widget] inside a [ProviderScope] and a [MaterialApp] configured
/// like the real app (themes and localizations).
///
/// Tests run in French by default; pass [locale] to check another language
/// and [themeMode] to render the dark theme.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<Override> overrides = const [],
    Locale locale = const Locale('fr'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: widget,
        ),
      ),
    );
  }
}
