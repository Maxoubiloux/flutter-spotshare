import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/settings/presentation/controllers/theme_controller.dart';

/// System / light / dark choice.
class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = switch (ref.watch(themeControllerProvider)) {
      ThemeMode.system => AppThemePreference.system,
      ThemeMode.light => AppThemePreference.light,
      ThemeMode.dark => AppThemePreference.dark,
    };
    return SegmentedButton<AppThemePreference>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: AppThemePreference.system,
          icon: const Icon(Icons.brightness_auto_outlined),
          label: Text(l10n.settingsThemeSystem),
        ),
        ButtonSegment(
          value: AppThemePreference.light,
          icon: const Icon(Icons.light_mode_outlined),
          label: Text(l10n.settingsThemeLight),
        ),
        ButtonSegment(
          value: AppThemePreference.dark,
          icon: const Icon(Icons.dark_mode_outlined),
          label: Text(l10n.settingsThemeDark),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (values) =>
          ref.read(themeControllerProvider.notifier).set(values.single),
    );
  }
}
