import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// Material 3 themes of SpotShare.
///
/// The whole palette is derived from a single seed colour by
/// [ColorScheme.fromSeed]: widgets read roles (`primary`, `onSurface`...)
/// from `Theme.of(context).colorScheme` and never hard-code a colour, so
/// light and dark modes stay consistent and accessible.
abstract final class AppTheme {
  /// The only hard-coded colour of the app.
  static const _seed = Color(0xFF2E7D6B);

  static ThemeData light() => _base(ColorScheme.fromSeed(seedColor: _seed));

  static ThemeData dark() => _base(
    ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
  );

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      cardTheme: const CardThemeData(clipBehavior: Clip.antiAlias),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      extensions: const [AppSpacing.regular],
    );
  }
}
